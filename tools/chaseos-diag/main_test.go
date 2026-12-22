package main

import (
	"bytes"
	"context"
	"errors"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"runtime"
	"strings"
	"sync/atomic"
	"testing"
	"time"
)

// ---------- Fakes ----------

type fakeResolver struct {
	addrs []string
	err   error
}

func (f fakeResolver) LookupHost(ctx context.Context, host string) ([]string, error) {
	return f.addrs, f.err
}

type fakeHTTP struct {
	status int
	err    error
}

func (f fakeHTTP) Do(req *http.Request) (*http.Response, error) {
	if f.err != nil {
		return nil, f.err
	}
	return &http.Response{
		StatusCode: f.status,
		Body:       io.NopCloser(strings.NewReader("ok")),
	}, nil
}

// fakeConfig monta un sistema falso completo y verde en un directorio temporal.
func fakeConfig(t *testing.T) *Config {
	t.Helper()
	root := t.TempDir()
	proc := filepath.Join(root, "proc")
	sys := filepath.Join(root, "sys")
	dev := filepath.Join(root, "dev")
	bin := filepath.Join(root, "bin")
	write := func(path, content string) {
		t.Helper()
		if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(path, []byte(content), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	mkdir := func(path string) {
		t.Helper()
		if err := os.MkdirAll(path, 0o755); err != nil {
			t.Fatal(err)
		}
	}

	write(filepath.Join(proc, "sys/kernel/osrelease"), "6.6.30-0-lts\n")
	write(filepath.Join(proc, "meminfo"), "MemTotal:        8000000 kB\nMemFree:         4000000 kB\nMemAvailable:    6000000 kB\n")
	write(filepath.Join(proc, "cpuinfo"), "processor\t: 0\nmodel name\t: CPU de prueba\nprocessor\t: 1\nmodel name\t: CPU de prueba\n")
	// Puerta de enlace 192.168.1.1 en hex con bytes invertidos: 0101A8C0.
	write(filepath.Join(proc, "net/route"),
		"Iface\tDestination\tGateway\tFlags\nwlan0\t00000000\t0101A8C0\t0003\n")
	write(filepath.Join(proc, "mounts"),
		"/dev/sda1 /media/usb vfat rw,relatime 0 0\n"+
			"overlay / overlay rw 0 0\n"+
			"/dev/sda2 /mnt/chasedata ext4 rw,relatime 0 0\n")

	mkdir(filepath.Join(dev, "dri"))
	write(filepath.Join(dev, "dri/card0"), "")
	mkdir(filepath.Join(dev, "input"))
	write(filepath.Join(dev, "input/event0"), "")
	write(filepath.Join(dev, "input/event1"), "")

	mkdir(filepath.Join(sys, "class/net/wlan0/wireless"))
	mkdir(filepath.Join(sys, "class/net/eth0"))
	write(filepath.Join(sys, "block/sda/size"), "62500000\n") // ~32 GB
	write(filepath.Join(sys, "block/sda/removable"), "1\n")
	write(filepath.Join(sys, "block/nvme0n1/size"), "500000000\n")
	write(filepath.Join(sys, "block/nvme0n1/removable"), "0\n")
	write(filepath.Join(sys, "block/loop0/size"), "1000\n")

	for _, pkg := range append(append(append([]string{}, keyPackages...), desktopPackages...), "chase", "Xorg") {
		write(filepath.Join(bin, pkg), "#!/bin/sh\n")
		if err := os.Chmod(filepath.Join(bin, pkg), 0o755); err != nil {
			t.Fatal(err)
		}
	}

	cfg := &Config{
		ProcRoot:      proc,
		SysRoot:       sys,
		DevRoot:       dev,
		PathEnv:       bin,
		Resolver:      fakeResolver{addrs: []string{"93.184.215.14"}},
		HTTPClient:    fakeHTTP{status: 200},
		DNSHost:       "example.com",
		HTTPSURL:      "https://example.com/",
		GlobalTimeout: 5 * time.Second,
		MaxParallel:   4,
		Now:           func() time.Time { return time.Date(2026, 12, 22, 11, 30, 0, 0, time.Local) },
		MediaGlobs:    []string{filepath.Join(root, "media/*")},
	}
	cfg.Interfaces = func() ([]IfaceInfo, error) {
		return []IfaceInfo{
			{Name: "lo", Up: true, IPs: []string{"127.0.0.1"}},
			{Name: "wlan0", Up: true, MAC: "aa:bb:cc:dd:ee:ff", IPs: []string{"192.168.1.20"}},
		}, nil
	}
	cfg.LookPath = func(name string) (string, bool) { return lookPathIn(cfg.PathEnv, name) }
	cfg.RunCmd = func(ctx context.Context, name string, args ...string) (string, error) {
		switch {
		case name == "dmesg":
			return "iwlwifi 0000:02:00.0: loaded firmware version 72.0\n", nil
		case strings.HasSuffix(name, "iw"):
			return "BSS aa:bb:cc:dd:ee:ff(on wlan0)\n\tSSID: CasaDeLucas\n\tSSID: Vecino\n", nil
		case strings.HasSuffix(name, "chase"):
			return "chase 0.48.0\n", nil
		}
		return "", errors.New("comando no previsto: " + name)
	}
	return cfg
}

// ---------- Enmascarado ----------

func TestEnmascarado(t *testing.T) {
	cases := []struct{ in, want string }{
		{"MAC aa:bb:cc:dd:ee:ff fin", "MAC **:**:**:**:**:ff fin"},
		{"MAC AA-BB-CC-DD-EE-11 fin", "MAC **:**:**:**:**:11 fin"},
		{"IP pública 93.184.215.14 fin", "IP pública 93.184.*.* fin"},
		{"IP de casa 192.168.1.20 fin", "IP de casa 192.168.1.20 fin"},
		{"IP local 127.0.0.1 fin", "IP local 127.0.0.1 fin"},
		{"router 10.0.0.1 fin", "router 10.0.0.1 fin"},
		{"SSID: CasaDeLucas", "SSID: CasaDeLucas"},
		{"hora 15:04:05 fin", "hora 15:04:05 fin"},
	}
	for _, c := range cases {
		if got := sanitize(c.in); got != c.want {
			t.Errorf("sanitize(%q) = %q, quiero %q", c.in, got, c.want)
		}
	}
	if strings.Contains(sanitize("aa:bb:cc:dd:ee:ff"), "aa:bb") {
		t.Error("la MAC completa no debe salir")
	}
}

// ---------- Semáforos según entradas falsas ----------

func TestDiagnosticoCompletoVerde(t *testing.T) {
	cfg := fakeConfig(t)
	report := runDiagnostics(cfg, allChecks())
	if report.ExitCode() != 0 {
		t.Fatalf("esperaba todo verde, informe:\n%s", report.Render())
	}
	text := report.Render()
	for _, want := range []string{"🟢 Sistema", "🟢 Red", "🟢 Wi-Fi", "CasaDeLucas", "192.168.1.20", "chase 0.48.0"} {
		if !strings.Contains(text, want) {
			t.Errorf("el informe no contiene %q:\n%s", want, text)
		}
	}
	if strings.Contains(text, "aa:bb:cc") {
		t.Errorf("el informe filtra una MAC completa:\n%s", text)
	}
}

func TestRedSinIPRojo(t *testing.T) {
	cfg := fakeConfig(t)
	cfg.Interfaces = func() ([]IfaceInfo, error) {
		return []IfaceInfo{{Name: "lo", Up: true, IPs: []string{"127.0.0.1"}}}, nil
	}
	res := checkRed(context.Background(), cfg)
	if res.Status != StatusRed || res.Next == "" {
		t.Fatalf("sin IP debe ser rojo con siguiente paso: %+v", res)
	}
}

func TestRedDNSFallaAmarillo(t *testing.T) {
	cfg := fakeConfig(t)
	cfg.Resolver = fakeResolver{err: errors.New("sin DNS")}
	res := checkRed(context.Background(), cfg)
	if res.Status != StatusYellow || !strings.Contains(res.Next, "DNS") {
		t.Fatalf("DNS caído debe ser amarillo con paso sobre DNS: %+v", res)
	}
}

func TestWifiErrorFirmwareRojo(t *testing.T) {
	cfg := fakeConfig(t)
	base := cfg.RunCmd
	cfg.RunCmd = func(ctx context.Context, name string, args ...string) (string, error) {
		if name == "dmesg" {
			return "Direct firmware load for iwlwifi.ucode failed with error -2\n", nil
		}
		return base(ctx, name, args...)
	}
	res := checkWifi(context.Background(), cfg)
	if res.Status != StatusRed || !strings.Contains(res.Next, "firmware") {
		t.Fatalf("error de firmware debe ser rojo: %+v", res)
	}
}

func TestWifiSinInterfazAmarillo(t *testing.T) {
	cfg := fakeConfig(t)
	if err := os.RemoveAll(filepath.Join(cfg.SysRoot, "class/net/wlan0")); err != nil {
		t.Fatal(err)
	}
	res := checkWifi(context.Background(), cfg)
	if res.Status != StatusYellow || res.Next == "" {
		t.Fatalf("sin wifi debe ser amarillo con siguiente paso: %+v", res)
	}
}

func TestPaquetesFaltantesAmarillo(t *testing.T) {
	cfg := fakeConfig(t)
	if err := os.Remove(filepath.Join(cfg.PathEnv, "netsurf")); err != nil {
		t.Fatal(err)
	}
	res := checkPaquetes(context.Background(), cfg)
	if res.Status != StatusYellow {
		t.Fatalf("un paquete faltante debe ser amarillo: %+v", res)
	}
	joined := strings.Join(res.Details, " ")
	if !strings.Contains(joined, "Faltan: netsurf") {
		t.Fatalf("debe nombrar el faltante: %s", joined)
	}
}

func TestPersistenciaSesionRAMAmarillo(t *testing.T) {
	cfg := fakeConfig(t)
	mounts := "overlay / overlay rw 0 0\n"
	if err := os.WriteFile(filepath.Join(cfg.ProcRoot, "mounts"), []byte(mounts), 0o644); err != nil {
		t.Fatal(err)
	}
	res := checkDisco(context.Background(), cfg)
	if res.Status != StatusYellow || !strings.Contains(strings.Join(res.Details, " "), "memoria RAM") {
		t.Fatalf("sesión RAM sin persistencia debe ser amarillo: %+v", res)
	}
}

func TestChaseAusenteRojo(t *testing.T) {
	cfg := fakeConfig(t)
	if err := os.Remove(filepath.Join(cfg.PathEnv, "chase")); err != nil {
		t.Fatal(err)
	}
	res := checkChase(context.Background(), cfg)
	if res.Status != StatusRed || res.Next == "" {
		t.Fatalf("sin Chase debe ser rojo con siguiente paso: %+v", res)
	}
}

// ---------- Paralelismo: cota, orden determinista y timeout sin fugas ----------

func TestParalelismoConCotaYOrdenDeterminista(t *testing.T) {
	cfg := fakeConfig(t)
	cfg.MaxParallel = 2
	var current, maxSeen atomic.Int32
	var checks []namedCheck
	// Delays decrecientes: si el orden dependiera de quién termina primero,
	// saldría invertido. Debe salir en el orden de entrada.
	for i := 0; i < 6; i++ {
		i := i
		area := string(rune('A' + i))
		checks = append(checks, namedCheck{
			id: area, area: area,
			fn: func(ctx context.Context, cfg *Config) CheckResult {
				now := current.Add(1)
				for {
					old := maxSeen.Load()
					if now <= old || maxSeen.CompareAndSwap(old, now) {
						break
					}
				}
				time.Sleep(time.Duration(60-i*10) * time.Millisecond)
				current.Add(-1)
				return CheckResult{Area: area, Status: StatusGreen}
			},
		})
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	start := time.Now()
	results := runChecks(ctx, cfg, checks)
	elapsed := time.Since(start)

	for i, res := range results {
		want := string(rune('A' + i))
		if res.Area != want {
			t.Fatalf("orden no determinista: posición %d = %s, quiero %s", i, res.Area, want)
		}
	}
	if got := maxSeen.Load(); got > 2 {
		t.Fatalf("la cota de concurrencia se rompió: %d en paralelo, máximo 2", got)
	} else if got < 2 {
		t.Fatalf("no hubo paralelismo real: máximo observado %d", got)
	}
	// En serie serían 210 ms; con cota 2 debe ser claramente menos.
	if elapsed > 200*time.Millisecond {
		t.Fatalf("tardó %v; parece secuencial", elapsed)
	}
}

func TestTimeoutSinRespuestaYSinFugas(t *testing.T) {
	cfg := fakeConfig(t)
	cfg.MaxParallel = 2
	var cancelled atomic.Int32
	blocking := func(area string) namedCheck {
		return namedCheck{id: area, area: area, fn: func(ctx context.Context, cfg *Config) CheckResult {
			<-ctx.Done() // chequeo colgado que respeta el contexto
			cancelled.Add(1)
			return CheckResult{Area: area, Status: StatusGreen}
		}}
	}
	checks := []namedCheck{blocking("Uno"), blocking("Dos"), blocking("Tres")}

	baseline := runtime.NumGoroutine()
	ctx, cancel := context.WithTimeout(context.Background(), 100*time.Millisecond)
	defer cancel()
	start := time.Now()
	results := runChecks(ctx, cfg, checks)
	elapsed := time.Since(start)

	if elapsed > time.Second {
		t.Fatalf("el timeout no cortó a tiempo: %v", elapsed)
	}
	for _, res := range results {
		if res.Status != StatusYellow || !strings.Contains(strings.Join(res.Details, " "), "Sin respuesta") {
			t.Fatalf("al vencer el timeout debe declarar «sin respuesta»: %+v", res)
		}
	}
	// Las goroutines deben morir tras la cancelación: nada de huérfanos.
	deadline := time.Now().Add(2 * time.Second)
	for time.Now().Before(deadline) {
		if runtime.NumGoroutine() <= baseline+1 && cancelled.Load() >= 2 {
			return
		}
		time.Sleep(10 * time.Millisecond)
	}
	t.Fatalf("fuga de goroutines: base %d, ahora %d, canceladas %d",
		baseline, runtime.NumGoroutine(), cancelled.Load())
}

// ---------- Exportar ----------

func TestExportarRutaExplicita(t *testing.T) {
	cfg := fakeConfig(t)
	target := filepath.Join(t.TempDir(), "sub", "informe.txt")
	var out, errBuf bytes.Buffer
	code := run([]string{"exportar", target}, cfg, &out, &errBuf)
	if code != 0 {
		t.Fatalf("exportar verde debe salir 0, salió %d:\n%s", code, out.String())
	}
	content, err := os.ReadFile(target)
	if err != nil {
		t.Fatalf("no se escribió el informe: %v", err)
	}
	if !strings.Contains(string(content), "ChaseOS — diagnóstico") {
		t.Fatalf("contenido inesperado:\n%s", content)
	}
	if !strings.Contains(out.String(), "Informe guardado en: "+target) {
		t.Fatalf("debe decir dónde lo guardó:\n%s", out.String())
	}
}

func TestExportarDirectorioTemporal(t *testing.T) {
	cfg := fakeConfig(t)
	dir := t.TempDir()
	var out, errBuf bytes.Buffer
	if code := run([]string{"exportar", dir}, cfg, &out, &errBuf); code != 0 {
		t.Fatalf("salió %d:\n%s", code, out.String())
	}
	matches, _ := filepath.Glob(filepath.Join(dir, "chaseos-diag-*.txt"))
	if len(matches) != 1 {
		t.Fatalf("esperaba un chaseos-diag-<fecha>.txt en el directorio, hay %v", matches)
	}
}

func TestExportarMedioRemovibleAutomatico(t *testing.T) {
	cfg := fakeConfig(t)
	// Medio removible montado dentro del sistema falso.
	mediaDir := filepath.Join(filepath.Dir(cfg.ProcRoot), "media", "usb")
	if err := os.MkdirAll(mediaDir, 0o755); err != nil {
		t.Fatal(err)
	}
	mounts := "/dev/sda1 " + mediaDir + " vfat rw,relatime 0 0\n" +
		"overlay / overlay rw 0 0\n" +
		"/dev/sda2 /mnt/chasedata ext4 rw,relatime 0 0\n"
	if err := os.WriteFile(filepath.Join(cfg.ProcRoot, "mounts"), []byte(mounts), 0o644); err != nil {
		t.Fatal(err)
	}
	var out, errBuf bytes.Buffer
	if code := run([]string{"exportar"}, cfg, &out, &errBuf); code != 0 {
		t.Fatalf("salió %d:\n%s", code, out.String())
	}
	matches, _ := filepath.Glob(filepath.Join(mediaDir, "chaseos-diag-*.txt"))
	if len(matches) != 1 {
		t.Fatalf("esperaba el informe en el medio removible, hay %v\n%s", matches, out.String())
	}
}

func TestExportarSinMedioNoEscribeEnInterno(t *testing.T) {
	cfg := fakeConfig(t)
	// Solo disco interno montado en la zona de medios: no debe escribir ahí.
	internal := filepath.Join(filepath.Dir(cfg.ProcRoot), "media", "interno")
	if err := os.MkdirAll(internal, 0o755); err != nil {
		t.Fatal(err)
	}
	mounts := "/dev/nvme0n1p2 " + internal + " ext4 rw,relatime 0 0\n" +
		"overlay / overlay rw 0 0\n"
	if err := os.WriteFile(filepath.Join(cfg.ProcRoot, "mounts"), []byte(mounts), 0o644); err != nil {
		t.Fatal(err)
	}
	var out, errBuf bytes.Buffer
	code := run([]string{"exportar"}, cfg, &out, &errBuf)
	if code != 1 {
		t.Fatalf("sin medio removible debe salir 1, salió %d", code)
	}
	if !strings.Contains(out.String(), "No escribí nada en el disco interno") {
		t.Fatalf("debe explicarlo y ofrecer ruta manual:\n%s", out.String())
	}
	matches, _ := filepath.Glob(filepath.Join(internal, "*"))
	if len(matches) != 0 {
		t.Fatalf("escribió en disco interno: %v", matches)
	}
}

// ---------- CLI: subcomandos y códigos de salida ----------

func TestCLI(t *testing.T) {
	cfg := fakeConfig(t)
	var out, errBuf bytes.Buffer

	if code := run([]string{"ayuda"}, cfg, &out, &errBuf); code != 0 {
		t.Fatalf("ayuda debe salir 0, salió %d", code)
	}
	if !strings.Contains(out.String(), "chaseos-diag red") {
		t.Fatalf("la ayuda debe explicar los subcomandos:\n%s", out.String())
	}

	out.Reset()
	errBuf.Reset()
	if code := run([]string{"inventado"}, cfg, &out, &errBuf); code != 2 {
		t.Fatalf("comando desconocido debe salir 2, salió %d", code)
	}
	if code := run([]string{"red", "sobra"}, cfg, &out, &errBuf); code != 2 {
		t.Fatalf("argumentos de más debe salir 2, salió %d", code)
	}

	out.Reset()
	if code := run([]string{"red"}, cfg, &out, &errBuf); code != 0 {
		t.Fatalf("red en verde debe salir 0, salió %d:\n%s", code, out.String())
	}
	text := out.String()
	if !strings.Contains(text, "Red") || !strings.Contains(text, "Wi-Fi") {
		t.Fatalf("«red» debe mostrar red y Wi-Fi:\n%s", text)
	}
	if strings.Contains(text, "Paquetes clave") || strings.Contains(text, "Disco y persistencia") {
		t.Fatalf("«red» no debe mostrar las demás áreas:\n%s", text)
	}

	// Con un aviso, el diagnóstico completo sale 1.
	if err := os.Remove(filepath.Join(cfg.PathEnv, "nano")); err != nil {
		t.Fatal(err)
	}
	out.Reset()
	if code := run(nil, cfg, &out, &errBuf); code != 1 {
		t.Fatalf("con amarillo debe salir 1, salió %d:\n%s", code, out.String())
	}
	if !strings.Contains(out.String(), "Siguiente paso:") {
		t.Fatalf("lo no verde debe traer siguiente paso:\n%s", out.String())
	}
}
