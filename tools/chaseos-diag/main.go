// chaseos-diag: diagnóstico legible en español para la sesión live de ChaseOS.
//
// Solo biblioteca estándar de Go. Los chequeos independientes corren en
// paralelo con goroutines, con una cota de concurrencia (semáforo), un
// contexto con timeout global y resultados ordenados de forma determinista.
// La salida es apta para pegar en un chat: no incluye contraseñas, ni MAC
// completas, ni IP públicas completas.
package main

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"net"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"sort"
	"strconv"
	"strings"
	"syscall"
	"time"
)

// ---------- Semáforo de estado ----------

type Status int

const (
	StatusGreen Status = iota
	StatusYellow
	StatusRed
)

func (s Status) Emoji() string {
	switch s {
	case StatusGreen:
		return "🟢"
	case StatusYellow:
		return "🟡"
	default:
		return "🔴"
	}
}

func (s Status) Word() string {
	switch s {
	case StatusGreen:
		return "bien"
	case StatusYellow:
		return "con avisos"
	default:
		return "con problemas"
	}
}

// worse devuelve el peor de dos estados.
func worse(a, b Status) Status {
	if b > a {
		return b
	}
	return a
}

type CheckResult struct {
	Area    string
	Status  Status
	Details []string
	Next    string // siguiente paso en lenguaje llano; vacío si todo verde
}

type namedCheck struct {
	id   string
	area string
	fn   func(ctx context.Context, cfg *Config) CheckResult
}

// ---------- Configuración inyectable (para tests) ----------

type Resolver interface {
	LookupHost(ctx context.Context, host string) ([]string, error)
}

type HTTPDoer interface {
	Do(req *http.Request) (*http.Response, error)
}

type IfaceInfo struct {
	Name string
	Up   bool
	MAC  string
	IPs  []string
}

type Config struct {
	ProcRoot string // raíz de /proc
	SysRoot  string // raíz de /sys
	DevRoot  string // raíz de /dev
	PathEnv  string // PATH para buscar programas

	Resolver   Resolver
	HTTPClient HTTPDoer
	DNSHost    string
	HTTPSURL   string

	// Interfaces devuelve las interfaces de red con sus IP. Inyectable.
	Interfaces func() ([]IfaceInfo, error)
	// LookPath busca un programa en PathEnv. Inyectable.
	LookPath func(name string) (string, bool)
	// RunCmd ejecuta un comando con contexto (dmesg, iw, chase). Inyectable.
	RunCmd func(ctx context.Context, name string, args ...string) (string, error)

	GlobalTimeout time.Duration
	MaxParallel   int
	Now           func() time.Time

	// MediaGlobs: patrones donde buscar un medio removible montado para
	// exportar sin ruta. Nunca se escribe en disco interno por defecto.
	MediaGlobs []string
}

func defaultConfig() *Config {
	cfg := &Config{
		ProcRoot:      "/proc",
		SysRoot:       "/sys",
		DevRoot:       "/dev",
		PathEnv:       os.Getenv("PATH"),
		Resolver:      net.DefaultResolver,
		HTTPClient:    &http.Client{},
		DNSHost:       "example.com",
		HTTPSURL:      "https://example.com/",
		GlobalTimeout: 12 * time.Second,
		MaxParallel:   4,
		Now:           time.Now,
		MediaGlobs:    []string{"/media/*", "/mnt/chasedata*"},
	}
	cfg.Interfaces = realInterfaces
	cfg.LookPath = func(name string) (string, bool) { return lookPathIn(cfg.PathEnv, name) }
	cfg.RunCmd = func(ctx context.Context, name string, args ...string) (string, error) {
		return realRunCmd(ctx, cfg.PathEnv, name, args...)
	}
	return cfg
}

func realInterfaces() ([]IfaceInfo, error) {
	ifs, err := net.Interfaces()
	if err != nil {
		return nil, err
	}
	out := make([]IfaceInfo, 0, len(ifs))
	for _, ifc := range ifs {
		info := IfaceInfo{
			Name: ifc.Name,
			Up:   ifc.Flags&net.FlagUp != 0,
			MAC:  ifc.HardwareAddr.String(),
		}
		addrs, err := ifc.Addrs()
		if err == nil {
			for _, a := range addrs {
				switch v := a.(type) {
				case *net.IPNet:
					info.IPs = append(info.IPs, v.IP.String())
				case *net.IPAddr:
					info.IPs = append(info.IPs, v.IP.String())
				}
			}
		}
		out = append(out, info)
	}
	sort.Slice(out, func(i, j int) bool { return out[i].Name < out[j].Name })
	return out, nil
}

func lookPathIn(pathEnv, name string) (string, bool) {
	if strings.Contains(name, "/") {
		if isExecutable(name) {
			return name, true
		}
		return "", false
	}
	for _, dir := range filepath.SplitList(pathEnv) {
		if dir == "" {
			dir = "."
		}
		candidate := filepath.Join(dir, name)
		if isExecutable(candidate) {
			return candidate, true
		}
	}
	return "", false
}

func isExecutable(path string) bool {
	st, err := os.Stat(path)
	return err == nil && !st.IsDir() && st.Mode()&0o111 != 0
}

// limitedBuffer evita que un comando ruidoso (dmesg) llene la memoria.
type limitedBuffer struct {
	buf   bytes.Buffer
	limit int
}

func (b *limitedBuffer) Write(p []byte) (int, error) {
	if b.buf.Len() < b.limit {
		room := b.limit - b.buf.Len()
		if len(p) > room {
			b.buf.Write(p[:room])
		} else {
			b.buf.Write(p)
		}
	}
	return len(p), nil
}

func realRunCmd(ctx context.Context, pathEnv, name string, args ...string) (string, error) {
	cmd := exec.CommandContext(ctx, name, args...)
	cmd.Stdin = nil
	cmd.WaitDelay = time.Second // no dejar huérfanos esperando tuberías
	if pathEnv != "" {
		cmd.Env = append(os.Environ(), "PATH="+pathEnv)
	}
	out := &limitedBuffer{limit: 256 * 1024}
	cmd.Stdout = out
	cmd.Stderr = out
	err := cmd.Run()
	return out.buf.String(), err
}

// ---------- Enmascarado (salida apta para pegar en un chat) ----------

var (
	macRe      = regexp.MustCompile(`(?i)\b(?:[0-9a-f]{2}[:-]){5}[0-9a-f]{2}\b`)
	ipv4Re     = regexp.MustCompile(`\b(?:\d{1,3}\.){3}\d{1,3}\b`)
	ipv6Re     = regexp.MustCompile(`(?i)\b(?:[0-9a-f]{0,4}:){2,7}[0-9a-f]{0,4}\b`)
	partNvmeRe = regexp.MustCompile(`p\d+$`)
	partStdRe  = regexp.MustCompile(`\d+$`)
)

// maskMAC deja solo el último octeto: **:**:**:**:**:ab
func maskMAC(mac string) string {
	parts := strings.FieldsFunc(mac, func(r rune) bool { return r == ':' || r == '-' })
	if len(parts) == 0 {
		return "**:**:**:**:**:**"
	}
	return "**:**:**:**:**:" + strings.ToLower(parts[len(parts)-1])
}

// maskIP enmascara las IP públicas; las privadas/locales se muestran porque
// ayudan a diagnosticar la red de la casa y no identifican a nadie fuera.
func maskIP(s string) string {
	ip := net.ParseIP(s)
	if ip == nil {
		return s
	}
	if ip.IsPrivate() || ip.IsLoopback() || ip.IsLinkLocalUnicast() || ip.IsLinkLocalMulticast() {
		return s
	}
	if v4 := ip.To4(); v4 != nil {
		return fmt.Sprintf("%d.%d.*.*", v4[0], v4[1])
	}
	parts := strings.Split(s, ":")
	if len(parts) >= 2 {
		return parts[0] + ":" + parts[1] + ":*:*:*:*:*:*"
	}
	return "*"
}

// sanitize enmascara MAC completas e IP públicas en cualquier texto.
// Los nombres de red Wi-Fi (SSID) sí pueden salir.
func sanitize(text string) string {
	text = macRe.ReplaceAllStringFunc(text, maskMAC)
	text = ipv4Re.ReplaceAllStringFunc(text, maskIP)
	text = ipv6Re.ReplaceAllStringFunc(text, func(m string) string {
		if net.ParseIP(m) == nil {
			return m // no era una IP (p. ej. una hora 15:04:05)
		}
		return maskIP(m)
	})
	return text
}

// ---------- Utilidades de lectura del sistema ----------

func readTrim(path string) (string, bool) {
	b, err := os.ReadFile(path)
	if err != nil {
		return "", false
	}
	return strings.TrimSpace(string(b)), true
}

func exists(path string) bool {
	_, err := os.Stat(path)
	return err == nil
}

func listNames(dir string) []string {
	entries, err := os.ReadDir(dir)
	if err != nil {
		return nil
	}
	names := make([]string, 0, len(entries))
	for _, e := range entries {
		names = append(names, e.Name())
	}
	sort.Strings(names)
	return names
}

func humanBytes(n uint64) string {
	const unit = 1024
	if n < unit {
		return fmt.Sprintf("%d B", n)
	}
	div, exp := uint64(unit), 0
	for v := n / unit; v >= unit; v /= unit {
		div *= unit
		exp++
	}
	units := []string{"KiB", "MiB", "GiB", "TiB"}
	value := fmt.Sprintf("%.1f", float64(n)/float64(div))
	value = strings.Replace(value, ".", ",", 1) // decimal con coma, en español
	return value + " " + units[exp]
}

// ---------- Chequeos ----------

func checkSistema(ctx context.Context, cfg *Config) CheckResult {
	res := CheckResult{Area: "Sistema", Status: StatusGreen}
	found := 0

	if kernel, ok := readTrim(filepath.Join(cfg.ProcRoot, "sys/kernel/osrelease")); ok && kernel != "" {
		res.Details = append(res.Details, "Kernel (núcleo del sistema): "+kernel)
		found++
	} else {
		res.Details = append(res.Details, "Kernel: no pude leerlo")
	}

	if meminfo, ok := readTrim(filepath.Join(cfg.ProcRoot, "meminfo")); ok {
		var total, available uint64
		for _, line := range strings.Split(meminfo, "\n") {
			fields := strings.Fields(line)
			if len(fields) < 2 {
				continue
			}
			kb, err := strconv.ParseUint(fields[1], 10, 64)
			if err != nil {
				continue
			}
			switch fields[0] {
			case "MemTotal:":
				total = kb * 1024
			case "MemAvailable:":
				available = kb * 1024
			case "MemFree:":
				if available == 0 {
					available = kb * 1024
				}
			}
		}
		if total > 0 {
			res.Details = append(res.Details, fmt.Sprintf("Memoria RAM: %s en total, %s libre para usar",
				humanBytes(total), humanBytes(available)))
			found++
			if available > 0 && available < 200*1024*1024 {
				res.Status = worse(res.Status, StatusYellow)
				res.Next = "queda muy poca memoria libre; cierra programas que no uses y vuelve a correr el diagnóstico."
			}
		}
	}
	if found < 2 {
		res.Details = append(res.Details, "Memoria RAM: no pude leerla")
	}

	if cpuinfo, ok := readTrim(filepath.Join(cfg.ProcRoot, "cpuinfo")); ok {
		cores := 0
		model := ""
		for _, line := range strings.Split(cpuinfo, "\n") {
			if strings.HasPrefix(line, "processor") {
				cores++
			}
			if model == "" && strings.HasPrefix(line, "model name") {
				if _, after, ok := strings.Cut(line, ":"); ok {
					model = strings.TrimSpace(after)
				}
			}
		}
		if cores > 0 {
			detail := fmt.Sprintf("Procesador: %d núcleo(s)", cores)
			if model != "" {
				detail += " — " + model
			}
			res.Details = append(res.Details, detail)
			found++
		}
	}

	switch {
	case found == 0:
		res.Status = StatusRed
		res.Next = "no pude leer casi nada del sistema; reinicia el equipo y, si sigue igual, exporta este informe y compártelo."
	case found < 3:
		res.Status = worse(res.Status, StatusYellow)
		if res.Next == "" {
			res.Next = "parte de la información del sistema no se pudo leer; no es grave por sí solo, revisa las demás áreas."
		}
	}
	return res
}

func checkPantalla(ctx context.Context, cfg *Config) CheckResult {
	res := CheckResult{Area: "Pantalla y entrada", Status: StatusGreen}

	dri := listNames(filepath.Join(cfg.DevRoot, "dri"))
	cards := 0
	for _, name := range dri {
		if strings.HasPrefix(name, "card") {
			cards++
		}
	}
	fb := exists(filepath.Join(cfg.DevRoot, "fb0"))
	videoOK := cards > 0 || fb
	switch {
	case cards > 0:
		res.Details = append(res.Details, fmt.Sprintf("Video: sí, hay tarjeta gráfica detectada (%d)", cards))
	case fb:
		res.Details = append(res.Details, "Video: sí, hay framebuffer (pantalla básica)")
	default:
		res.Details = append(res.Details, "Video: no detecté tarjeta gráfica ni framebuffer")
	}

	inputs := listNames(filepath.Join(cfg.DevRoot, "input"))
	events := 0
	for _, name := range inputs {
		if strings.HasPrefix(name, "event") || strings.HasPrefix(name, "mouse") {
			events++
		}
	}
	if events > 0 {
		res.Details = append(res.Details, fmt.Sprintf("Teclado/mouse (dispositivos de entrada): %d detectado(s)", events))
	} else {
		res.Details = append(res.Details, "Teclado/mouse: no detecté dispositivos de entrada")
	}

	switch {
	case !videoOK && events == 0:
		res.Status = StatusRed
		res.Next = "revisa el cable de la pantalla (HDMI) y que el teclado/mouse estén conectados; prueba otro puerto USB y reinicia."
	case !videoOK:
		res.Status = StatusYellow
		res.Next = "si la pantalla se ve bien, puede ser solo el modo básico de video; si no se ve, revisa el cable HDMI y prueba otro monitor o televisor."
	case events == 0:
		res.Status = StatusYellow
		res.Next = "conecta un teclado USB (si es inalámbrico, acerca el receptor) y vuelve a correr el diagnóstico."
	}
	return res
}

// defaultGateway lee la puerta de enlace por defecto de /proc/net/route.
func defaultGateway(cfg *Config) string {
	data, ok := readTrim(filepath.Join(cfg.ProcRoot, "net/route"))
	if !ok {
		return ""
	}
	for _, line := range strings.Split(data, "\n")[1:] {
		fields := strings.Fields(line)
		if len(fields) < 3 || fields[1] != "00000000" {
			continue
		}
		raw, err := strconv.ParseUint(fields[2], 16, 32)
		if err != nil || raw == 0 {
			continue
		}
		// En /proc/net/route la IP va en hexadecimal con los bytes invertidos.
		ip := net.IPv4(byte(raw), byte(raw>>8), byte(raw>>16), byte(raw>>24))
		return ip.String()
	}
	return ""
}

func usableIPs(ifaces []IfaceInfo) []struct {
	iface, ip string
} {
	var out []struct{ iface, ip string }
	for _, ifc := range ifaces {
		if ifc.Name == "lo" {
			continue
		}
		for _, ipStr := range ifc.IPs {
			ip := net.ParseIP(ipStr)
			if ip == nil || ip.IsLoopback() || ip.IsLinkLocalUnicast() {
				continue
			}
			out = append(out, struct{ iface, ip string }{ifc.Name, ipStr})
		}
	}
	sort.Slice(out, func(i, j int) bool {
		if out[i].iface != out[j].iface {
			return out[i].iface < out[j].iface
		}
		return out[i].ip < out[j].ip
	})
	return out
}

func checkRed(ctx context.Context, cfg *Config) CheckResult {
	res := CheckResult{Area: "Red", Status: StatusGreen}

	ifaces, err := cfg.Interfaces()
	if err != nil {
		ifaces = nil
	}
	ips := usableIPs(ifaces)
	hasIP := len(ips) > 0
	if hasIP {
		for _, entry := range ips {
			res.Details = append(res.Details, fmt.Sprintf("Dirección IP: sí, %s en %s", maskIP(entry.ip), entry.iface))
		}
	} else {
		res.Details = append(res.Details, "Dirección IP: no, ninguna interfaz tiene IP todavía")
	}
	for _, ifc := range ifaces {
		if ifc.Name != "lo" && ifc.MAC != "" {
			res.Details = append(res.Details, fmt.Sprintf("Interfaz %s: %s, MAC %s",
				ifc.Name, map[bool]string{true: "activa", false: "inactiva"}[ifc.Up], maskMAC(ifc.MAC)))
		}
	}

	gateway := defaultGateway(cfg)
	if gateway != "" {
		res.Details = append(res.Details, "Puerta de enlace (el router): "+maskIP(gateway))
	} else {
		res.Details = append(res.Details, "Puerta de enlace (el router): no detectada")
	}

	// DNS y HTTPS en paralelo entre sí, con timeout corto cada uno.
	type probe struct {
		ok     bool
		detail string
	}
	dnsCh := make(chan probe, 1)
	httpsCh := make(chan probe, 1)
	go func() {
		dctx, cancel := context.WithTimeout(ctx, 3*time.Second)
		defer cancel()
		addrs, err := cfg.Resolver.LookupHost(dctx, cfg.DNSHost)
		if err != nil || len(addrs) == 0 {
			dnsCh <- probe{false, "DNS (traducir nombres como example.com): no responde"}
			return
		}
		dnsCh <- probe{true, "DNS (traducir nombres como example.com): sí responde"}
	}()
	go func() {
		hctx, cancel := context.WithTimeout(ctx, 3*time.Second)
		defer cancel()
		req, err := http.NewRequestWithContext(hctx, http.MethodGet, cfg.HTTPSURL, nil)
		if err != nil {
			httpsCh <- probe{false, "Internet por HTTPS: no pude hacer la prueba"}
			return
		}
		req.Header.Set("User-Agent", "chaseos-diag")
		resp, err := cfg.HTTPClient.Do(req)
		if err != nil {
			httpsCh <- probe{false, "Internet por HTTPS: no responde"}
			return
		}
		io.Copy(io.Discard, io.LimitReader(resp.Body, 4096))
		resp.Body.Close()
		httpsCh <- probe{resp.StatusCode < 500,
			fmt.Sprintf("Internet por HTTPS: sí responde (código %d)", resp.StatusCode)}
	}()
	dns := <-dnsCh
	https := <-httpsCh
	res.Details = append(res.Details, dns.detail, https.detail)

	switch {
	case !hasIP:
		res.Status = StatusRed
		res.Next = "conecta el cable de red o conéctate a la Wi-Fi, espera unos segundos y repite el diagnóstico; si sigue sin IP, reinicia el router."
	case gateway == "":
		res.Status = StatusYellow
		res.Next = "hay IP pero no se ve el router; revisa que estés en la red correcta y que el router esté encendido."
	case !dns.ok:
		res.Status = StatusYellow
		res.Next = "hay conexión local pero el DNS no responde; prueba reiniciando el router o cambiando de red."
	case !https.ok:
		res.Status = StatusYellow
		res.Next = "la red local responde pero internet no; puede ser el proveedor o un portal cautivo (abre el navegador y acepta la página que aparezca)."
	}
	return res
}

// wirelessInterfaces lista interfaces con carpeta wireless o phy80211 en /sys.
func wirelessInterfaces(cfg *Config) []string {
	var out []string
	for _, name := range listNames(filepath.Join(cfg.SysRoot, "class/net")) {
		base := filepath.Join(cfg.SysRoot, "class/net", name)
		if exists(filepath.Join(base, "wireless")) || exists(filepath.Join(base, "phy80211")) {
			out = append(out, name)
		}
	}
	sort.Strings(out)
	return out
}

func parseSSIDs(scanDump string) []string {
	seen := map[string]bool{}
	var out []string
	for _, line := range strings.Split(scanDump, "\n") {
		trimmed := strings.TrimSpace(line)
		if strings.HasPrefix(trimmed, "SSID:") {
			ssid := strings.TrimSpace(strings.TrimPrefix(trimmed, "SSID:"))
			if ssid != "" && !seen[ssid] {
				seen[ssid] = true
				out = append(out, ssid)
			}
		}
	}
	sort.Strings(out)
	return out
}

func checkWifi(ctx context.Context, cfg *Config) CheckResult {
	res := CheckResult{Area: "Wi-Fi", Status: StatusGreen}
	wireless := wirelessInterfaces(cfg)
	if len(wireless) == 0 {
		res.Status = StatusYellow
		res.Details = append(res.Details, "Interfaz inalámbrica: no detecté ninguna")
		res.Next = "si este equipo debería tener Wi-Fi, puede faltar el controlador; mientras tanto usa cable de red o un adaptador Wi-Fi USB conocido."
		return res
	}
	iface := wireless[0]
	res.Details = append(res.Details, "Interfaz inalámbrica: sí, "+iface)

	// ¿Está conectada? IP en esa interfaz u operstate en "up".
	connected := false
	if ifaces, err := cfg.Interfaces(); err == nil {
		for _, entry := range usableIPs(ifaces) {
			if entry.iface == iface {
				connected = true
				res.Details = append(res.Details, "Conexión: sí, con IP "+maskIP(entry.ip))
			}
		}
	}
	if !connected {
		res.Details = append(res.Details, "Conexión: todavía no está conectada a una red")
		res.Status = worse(res.Status, StatusYellow)
		res.Next = "conéctate a tu red Wi-Fi desde el asistente de red y repite el diagnóstico."
	}

	// Firmware: solo si el registro del kernel (dmesg) se puede leer.
	dctx, cancel := context.WithTimeout(ctx, 2*time.Second)
	dmesg, err := cfg.RunCmd(dctx, "dmesg")
	cancel()
	if err != nil {
		res.Details = append(res.Details, "Firmware: no pude leer el registro del sistema (dmesg); eso por sí solo no es un fallo")
	} else {
		fwError, fwLoaded := false, false
		for _, line := range strings.Split(dmesg, "\n") {
			lower := strings.ToLower(line)
			if !strings.Contains(lower, "firmware") {
				continue
			}
			if strings.Contains(lower, "failed") || strings.Contains(lower, "error") ||
				strings.Contains(lower, "not found") || strings.Contains(lower, "could not") {
				fwError = true
			}
			if strings.Contains(lower, "loaded firmware") || strings.Contains(lower, "firmware loaded") ||
				(strings.Contains(lower, "direct firmware load") && !strings.Contains(lower, "failed")) {
				fwLoaded = true
			}
		}
		switch {
		case fwError && !fwLoaded:
			res.Status = StatusRed
			res.Details = append(res.Details, "Firmware: el registro muestra un error al cargar el firmware de la Wi-Fi")
			res.Next = "la Wi-Fi necesita su firmware y no cargó; usa cable de red o un adaptador Wi-Fi USB compatible, y exporta este informe para revisarlo."
		case fwError && fwLoaded:
			res.Status = worse(res.Status, StatusYellow)
			res.Details = append(res.Details, "Firmware: hubo un intento fallido, pero otro firmware sí cargó")
		case fwLoaded:
			res.Details = append(res.Details, "Firmware: cargado correctamente")
		default:
			res.Details = append(res.Details, "Firmware: el registro no menciona errores de firmware")
		}
	}

	// Redes visibles: solo si iw existe, leyendo la caché (scan dump) para
	// no disparar un escaneo nuevo ni tumbar la conexión.
	if _, ok := cfg.LookPath("iw"); ok {
		ictx, cancel := context.WithTimeout(ctx, 4*time.Second)
		out, err := cfg.RunCmd(ictx, "iw", "dev", iface, "scan", "dump")
		cancel()
		if err != nil {
			res.Details = append(res.Details, "Redes visibles: no pude listarlas (puede requerir permisos); no es necesariamente un fallo")
		} else if ssids := parseSSIDs(out); len(ssids) > 0 {
			if len(ssids) > 10 {
				ssids = ssids[:10]
			}
			res.Details = append(res.Details, "Redes visibles: "+strings.Join(ssids, ", "))
		} else {
			res.Details = append(res.Details, "Redes visibles: ninguna en la caché de escaneo todavía")
		}
	} else {
		res.Details = append(res.Details, "Redes visibles: no se pueden listar porque falta la herramienta iw")
	}
	return res
}

type mount struct {
	source, point, fstype, options string
}

func readMounts(cfg *Config) []mount {
	data, ok := readTrim(filepath.Join(cfg.ProcRoot, "mounts"))
	if !ok {
		data, ok = readTrim(filepath.Join(cfg.ProcRoot, "self/mounts"))
		if !ok {
			return nil
		}
	}
	var out []mount
	for _, line := range strings.Split(data, "\n") {
		fields := strings.Fields(line)
		if len(fields) < 4 {
			continue
		}
		unescape := func(s string) string {
			return strings.NewReplacer(`\040`, " ", `\011`, "\t", `\012`, "\n", `\134`, `\`).Replace(s)
		}
		out = append(out, mount{unescape(fields[0]), unescape(fields[1]), fields[2], fields[3]})
	}
	return out
}

func isDiskName(name string) bool {
	for _, prefix := range []string{"sd", "hd", "vd", "xvd", "nvme", "mmcblk"} {
		if strings.HasPrefix(name, prefix) {
			// Particiones: sda1, nvme0n1p1, mmcblk0p1 — se descartan si el
			// nombre termina en dígito tras una letra de partición conocida.
			if prefix == "nvme" || prefix == "mmcblk" {
				return !regexp.MustCompile(`p\d+$`).MatchString(name)
			}
			return !regexp.MustCompile(`\d+$`).MatchString(name)
		}
	}
	return false
}

func checkDisco(ctx context.Context, cfg *Config) CheckResult {
	res := CheckResult{Area: "Disco y persistencia", Status: StatusGreen}

	disks := []string{}
	for _, name := range listNames(filepath.Join(cfg.SysRoot, "block")) {
		if isDiskName(name) {
			disks = append(disks, name)
		}
	}
	if len(disks) == 0 {
		res.Status = StatusRed
		res.Details = append(res.Details, "Discos detectados: ninguno")
		res.Next = "revisa que el USB de ChaseOS esté bien conectado (prueba otro puerto) y que el disco interno tenga cables y energía."
	} else {
		for _, name := range disks {
			detail := "Disco detectado: " + name
			if sectors, ok := readTrim(filepath.Join(cfg.SysRoot, "block", name, "size")); ok {
				if n, err := strconv.ParseUint(sectors, 10, 64); err == nil && n > 0 {
					detail += " (" + humanBytes(n*512) + ")"
				}
			}
			if removable, ok := readTrim(filepath.Join(cfg.SysRoot, "block", name, "removable")); ok && removable == "1" {
				detail += ", removible (USB o tarjeta)"
			}
			res.Details = append(res.Details, detail)
		}
	}

	mounts := readMounts(cfg)
	persistence := ""
	rootType := ""
	for _, m := range mounts {
		lowerPoint := strings.ToLower(m.point)
		if strings.Contains(lowerPoint, "chasedata") || strings.Contains(lowerPoint, "chaseusb") {
			persistence = m.point
		}
		if m.point == "/" {
			rootType = m.fstype
		}
	}
	liveRAM := rootType == "overlay" || rootType == "tmpfs" || rootType == "squashfs" || rootType == "aufs"
	switch {
	case persistence != "":
		res.Details = append(res.Details, "Persistencia: sí, hay almacenamiento permanente montado en "+persistence)
	case liveRAM:
		res.Status = worse(res.Status, StatusYellow)
		res.Details = append(res.Details, "Sesión: en vivo desde memoria RAM (sin persistencia detectada)")
		res.Next = "lo que hagas en esta sesión se pierde al apagar; si tienes el USB de datos (CHASEDATA/ChaseUSB), conéctalo antes de arrancar para guardar cambios."
	case rootType != "":
		res.Details = append(res.Details, "Sesión: sistema en disco ("+rootType+"), los cambios se guardan")
	default:
		res.Status = worse(res.Status, StatusYellow)
		res.Details = append(res.Details, "Persistencia: no pude saber si esta sesión guarda cambios")
		if res.Next == "" {
			res.Next = "por seguridad, guarda tus archivos en un USB antes de apagar."
		}
	}
	return res
}

func checkChase(ctx context.Context, cfg *Config) CheckResult {
	res := CheckResult{Area: "Chase", Status: StatusGreen}
	path, ok := cfg.LookPath("chase")
	if !ok {
		res.Status = StatusRed
		res.Details = append(res.Details, "Binario de Chase: no lo encontré en el PATH")
		res.Next = "Chase no aparece instalado en esta sesión; verifica que arrancaste desde el USB de ChaseOS y exporta este informe."
		return res
	}
	res.Details = append(res.Details, "Binario de Chase: sí, en "+path)

	vctx, cancel := context.WithTimeout(ctx, 2*time.Second)
	out, err := cfg.RunCmd(vctx, path, "--version")
	if err != nil {
		// Algunas versiones responden a "version" sin guiones.
		out2, err2 := cfg.RunCmd(vctx, path, "version")
		if err2 == nil {
			out, err = out2, nil
		}
	}
	cancel()
	firstLine := ""
	for _, line := range strings.Split(out, "\n") {
		if strings.TrimSpace(line) != "" {
			firstLine = strings.TrimSpace(line)
			break
		}
	}
	if len(firstLine) > 120 {
		firstLine = firstLine[:120]
	}
	switch {
	case err == nil && firstLine != "":
		res.Details = append(res.Details, "Versión: "+sanitize(firstLine))
	case err == nil:
		res.Details = append(res.Details, "Versión: responde, pero no imprimió su versión")
		res.Status = StatusYellow
		res.Next = "Chase responde pero no dice su versión; si al abrirlo funciona, no es grave."
	default:
		res.Status = StatusYellow
		res.Details = append(res.Details, "Versión: el binario está, pero no respondió a tiempo o dio error")
		res.Next = "prueba abrir Chase normalmente; si no abre, exporta este informe y compártelo."
	}
	return res
}

// Paquetes clave de ambas ediciones; los de escritorio solo se
// exigen si hay servidor grafico (edicion terminal no los trae).
var keyPackages = []string{"wpa_supplicant", "dhcpcd", "iw", "nano", "rustyard", "chaseos-toon"}
var desktopPackages = []string{"netsurf", "mupdf", "pcmanfm"}

func checkPaquetes(ctx context.Context, cfg *Config) CheckResult {
	res := CheckResult{Area: "Paquetes clave", Status: StatusGreen}
	pkgs := append([]string{}, keyPackages...)
	if _, ok := cfg.LookPath("Xorg"); ok {
		pkgs = append(pkgs, desktopPackages...)
	}
	var present, missing []string
	for _, pkg := range pkgs {
		if _, ok := cfg.LookPath(pkg); ok {
			present = append(present, pkg)
		} else {
			missing = append(missing, pkg)
		}
	}
	if len(present) > 0 {
		res.Details = append(res.Details, "Presentes: "+strings.Join(present, ", "))
	}
	if len(missing) > 0 {
		res.Details = append(res.Details, "Faltan: "+strings.Join(missing, ", "))
		if len(present) == 0 {
			res.Status = StatusRed
			res.Next = "faltan todas las herramientas clave; esta imagen puede estar incompleta, vuelve a grabar el USB de ChaseOS."
		} else {
			res.Status = StatusYellow
			res.Next = "faltan algunas herramientas; si la que necesitas es de red (wpa_supplicant, dhcpcd, iw), la conexión Wi-Fi puede fallar."
		}
	}
	return res
}

func allChecks() []namedCheck {
	return []namedCheck{
		{"sistema", "Sistema", checkSistema},
		{"pantalla", "Pantalla y entrada", checkPantalla},
		{"red", "Red", checkRed},
		{"wifi", "Wi-Fi", checkWifi},
		{"disco", "Disco y persistencia", checkDisco},
		{"chase", "Chase", checkChase},
		{"paquetes", "Paquetes clave", checkPaquetes},
	}
}

// ---------- Ejecutor paralelo con cota y timeout ----------

// runChecks corre los chequeos en paralelo con un semáforo de capacidad
// cfg.MaxParallel. Al vencer el contexto global, los chequeos sin respuesta
// se declaran «sin respuesta» y la función regresa sin esperar huérfanos:
// el canal de resultados tiene capacidad para todos, así que una goroutine
// tardía nunca se bloquea al entregar. El orden de salida es el de entrada.
func runChecks(ctx context.Context, cfg *Config, checks []namedCheck) []CheckResult {
	maxParallel := cfg.MaxParallel
	if maxParallel < 1 {
		maxParallel = 1
	}
	type indexed struct {
		idx int
		res CheckResult
	}
	results := make(chan indexed, len(checks))
	sem := make(chan struct{}, maxParallel)

	for i, check := range checks {
		go func(idx int, check namedCheck) {
			select {
			case sem <- struct{}{}:
				defer func() { <-sem }()
			case <-ctx.Done():
				results <- indexed{idx, timeoutResult(check.area)}
				return
			}
			done := make(chan CheckResult, 1)
			go func() { done <- check.fn(ctx, cfg) }()
			select {
			case res := <-done:
				results <- indexed{idx, res}
			case <-ctx.Done():
				results <- indexed{idx, timeoutResult(check.area)}
			}
		}(i, check)
	}

	ordered := make([]CheckResult, len(checks))
	seen := make([]bool, len(checks))
	for received := 0; received < len(checks); received++ {
		select {
		case item := <-results:
			ordered[item.idx] = item.res
			seen[item.idx] = true
		case <-ctx.Done():
			// Recoger lo que ya haya llegado sin bloquear.
			for {
				select {
				case item := <-results:
					ordered[item.idx] = item.res
					seen[item.idx] = true
				default:
					for i, check := range checks {
						if !seen[i] {
							ordered[i] = timeoutResult(check.area)
						}
					}
					return ordered
				}
			}
		}
	}
	return ordered
}

func timeoutResult(area string) CheckResult {
	return CheckResult{
		Area:    area,
		Status:  StatusYellow,
		Details: []string{"Sin respuesta: este chequeo tardó demasiado y se detuvo para no colgar el diagnóstico"},
		Next:    "vuelve a correr el diagnóstico; si esta área siempre queda sin respuesta, exporta el informe y compártelo.",
	}
}

// ---------- Informe ----------

type Report struct {
	Generated time.Time
	Results   []CheckResult
}

func (r Report) Counts() (green, yellow, red int) {
	for _, res := range r.Results {
		switch res.Status {
		case StatusGreen:
			green++
		case StatusYellow:
			yellow++
		case StatusRed:
			red++
		}
	}
	return
}

func (r Report) ExitCode() int {
	_, yellow, red := r.Counts()
	if yellow+red > 0 {
		return 1
	}
	return 0
}

func (r Report) Render() string {
	var b strings.Builder
	green, yellow, red := r.Counts()
	b.WriteString("ChaseOS — diagnóstico de la sesión en vivo\n")
	b.WriteString("Fecha: " + r.Generated.Format("2006-01-02 15:04:05") + "\n")
	b.WriteString(fmt.Sprintf("Resumen: 🟢 %d bien · 🟡 %d con avisos · 🔴 %d con problemas\n", green, yellow, red))
	for _, res := range r.Results {
		b.WriteString(fmt.Sprintf("\n%s %s — %s\n", res.Status.Emoji(), res.Area, res.Status.Word()))
		for _, detail := range res.Details {
			b.WriteString("   • " + sanitize(detail) + "\n")
		}
		if res.Status != StatusGreen && res.Next != "" {
			b.WriteString("   Siguiente paso: " + sanitize(res.Next) + "\n")
		}
	}
	b.WriteString("\nEste informe no incluye contraseñas, MAC completas ni IP públicas completas; puedes pegarlo en un chat.\n")
	return b.String()
}

func runDiagnostics(cfg *Config, checks []namedCheck) Report {
	ctx, cancel := context.WithTimeout(context.Background(), cfg.GlobalTimeout)
	defer cancel()
	return Report{Generated: cfg.Now(), Results: runChecks(ctx, cfg, checks)}
}

// ---------- Exportar ----------

// findRemovableMedia busca un medio removible montado y escribible según
// cfg.MediaGlobs. Nunca devuelve un disco interno: si el dispositivo de
// origen se sabe no removible, se descarta.
func findRemovableMedia(cfg *Config) string {
	mounts := readMounts(cfg)
	var candidates []string
	for _, pattern := range cfg.MediaGlobs {
		matches, _ := filepath.Glob(pattern)
		candidates = append(candidates, matches...)
	}
	sort.Strings(candidates)
	for _, candidate := range candidates {
		st, err := os.Stat(candidate)
		if err != nil || !st.IsDir() || st.Mode()&0o222 == 0 {
			continue
		}
		if syscall.Access(candidate, 0x2) != nil { // W_OK
			continue
		}
		// Debe estar montado (él mismo o bajo un montaje que no sea la raíz).
		var best *mount
		for i := range mounts {
			m := &mounts[i]
			if m.point == "/" {
				continue
			}
			if candidate == m.point || strings.HasPrefix(candidate, m.point+"/") {
				if best == nil || len(m.point) > len(best.point) {
					best = m
				}
			}
		}
		if best == nil {
			continue
		}
		if hasOption(best.options, "ro") {
			continue
		}
		if removable, known := deviceRemovable(cfg, best.source); known && !removable {
			continue // disco interno: nunca por defecto
		}
		return candidate
	}
	return ""
}

func hasOption(options, want string) bool {
	for _, opt := range strings.Split(options, ",") {
		if opt == want {
			return true
		}
	}
	return false
}

// deviceRemovable dice si /dev/sda1 (o nvme0n1p1, mmcblk0p1) es removible
// según /sys/block/<disco>/removable. known=false si no se puede saber.
func deviceRemovable(cfg *Config, source string) (removable, known bool) {
	if !strings.HasPrefix(source, "/dev/") {
		return false, false
	}
	name := strings.TrimPrefix(source, "/dev/")
	disk := name
	switch {
	case strings.HasPrefix(name, "nvme") || strings.HasPrefix(name, "mmcblk"):
		disk = partNvmeRe.ReplaceAllString(name, "")
	default:
		disk = partStdRe.ReplaceAllString(name, "")
	}
	value, ok := readTrim(filepath.Join(cfg.SysRoot, "block", disk, "removable"))
	if !ok {
		return false, false
	}
	return value == "1", true
}

func exportFilename(now time.Time) string {
	return "chaseos-diag-" + now.Format("20060102-150405") + ".txt"
}

// writeReportFile escribe de forma atómica (temporal + renombrar).
func writeReportFile(path, content string) error {
	dir := filepath.Dir(path)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	tmp, err := os.CreateTemp(dir, ".chaseos-diag-*.tmp")
	if err != nil {
		return err
	}
	tmpName := tmp.Name()
	if _, err := tmp.WriteString(content); err != nil {
		tmp.Close()
		os.Remove(tmpName)
		return err
	}
	if err := tmp.Close(); err != nil {
		os.Remove(tmpName)
		return err
	}
	if err := os.Chmod(tmpName, 0o644); err != nil {
		os.Remove(tmpName)
		return err
	}
	return os.Rename(tmpName, path)
}

// ---------- CLI ----------

const usage = `chaseos-diag — diagnóstico legible de ChaseOS en vivo

Uso:
  chaseos-diag              Diagnóstico completo con semáforos 🟢🟡🔴
  chaseos-diag red          Solo red y Wi-Fi
  chaseos-diag exportar     Guarda el informe en un medio removible montado
                            (/media/* o /mnt/chasedata*); nunca en disco interno
  chaseos-diag exportar RUTA
                            Guarda el informe en RUTA (si RUTA es una carpeta,
                            crea chaseos-diag-<fecha>.txt dentro)
  chaseos-diag ayuda        Muestra esta ayuda

Códigos de salida: 0 = todo verde · 1 = hay amarillo o rojo · 2 = error de uso
La salida no incluye contraseñas, MAC completas ni IP públicas completas.
`

func run(args []string, cfg *Config, stdout, stderr io.Writer) int {
	if len(args) == 0 {
		report := runDiagnostics(cfg, allChecks())
		fmt.Fprint(stdout, report.Render())
		return report.ExitCode()
	}
	switch args[0] {
	case "ayuda", "-h", "--help", "help":
		if len(args) > 1 {
			fmt.Fprint(stderr, usage)
			return 2
		}
		fmt.Fprint(stdout, usage)
		return 0
	case "red":
		if len(args) > 1 {
			fmt.Fprint(stderr, usage)
			return 2
		}
		var checks []namedCheck
		for _, check := range allChecks() {
			if check.id == "red" || check.id == "wifi" {
				checks = append(checks, check)
			}
		}
		report := runDiagnostics(cfg, checks)
		fmt.Fprint(stdout, report.Render())
		return report.ExitCode()
	case "exportar":
		if len(args) > 2 {
			fmt.Fprint(stderr, usage)
			return 2
		}
		var target string
		if len(args) == 2 {
			target = args[1]
			if st, err := os.Stat(target); err == nil && st.IsDir() {
				target = filepath.Join(target, exportFilename(cfg.Now()))
			}
		} else {
			media := findRemovableMedia(cfg)
			if media == "" {
				fmt.Fprintln(stdout, "🟡 No encontré un medio removible montado y escribible (busqué en /media/* y /mnt/chasedata*).")
				fmt.Fprintln(stdout, "Siguiente paso: conecta un USB, espera a que se monte y repite «chaseos-diag exportar»;")
				fmt.Fprintln(stdout, "o indica la ruta a mano, por ejemplo: chaseos-diag exportar /media/usb/informe.txt")
				fmt.Fprintln(stdout, "No escribí nada en el disco interno.")
				return 1
			}
			target = filepath.Join(media, exportFilename(cfg.Now()))
		}
		report := runDiagnostics(cfg, allChecks())
		if err := writeReportFile(target, report.Render()); err != nil {
			fmt.Fprintf(stdout, "🔴 No pude guardar el informe en %s.\n", target)
			fmt.Fprintln(stdout, "Siguiente paso: revisa que la ruta exista y el medio sea escribible, o prueba otra ruta con «chaseos-diag exportar RUTA».")
			return 1
		}
		fmt.Fprint(stdout, report.Render())
		fmt.Fprintf(stdout, "\nInforme guardado en: %s\n", target)
		return report.ExitCode()
	default:
		fmt.Fprintf(stderr, "No reconozco el comando «%s».\n\n", args[0])
		fmt.Fprint(stderr, usage)
		return 2
	}
}

func main() {
	os.Exit(run(os.Args[1:], defaultConfig(), os.Stdout, os.Stderr))
}
