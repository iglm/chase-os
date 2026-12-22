# chaseos-diag

Diagnóstico legible en español para la sesión en vivo (live) de ChaseOS:
semáforos 🟢🟡🔴 por área y, cuando algo no está verde, el «siguiente paso»
en lenguaje llano, sin errores crudos en inglés. Solo biblioteca estándar
de Go, sin dependencias; binario estático linux/amd64.

## Uso

```sh
chaseos-diag              # diagnóstico completo
chaseos-diag red          # solo red y Wi-Fi
chaseos-diag exportar     # guarda el informe en un medio removible montado
                          # (/media/* o /mnt/chasedata*); nunca en disco interno
chaseos-diag exportar /ruta/informe.txt   # ruta manual (o una carpeta)
chaseos-diag ayuda
```

Áreas: sistema (kernel, RAM, CPU) · pantalla y entrada · red (IP, puerta de
enlace, DNS, HTTPS) · Wi-Fi (interfaz, firmware según `dmesg` si es legible,
redes visibles con `iw scan dump` si `iw` existe) · disco y persistencia
(sin montar nada) · Chase (binario y versión) · paquetes clave en el PATH
(`wpa_supplicant`, `dhcpcd`, `iw`, `netsurf`, `mupdf`, `nano`).

Códigos de salida: `0` todo verde · `1` hay amarillo o rojo · `2` error de uso.

La salida es apta para pegar en un chat: sin contraseñas, sin MAC completas
ni IP públicas completas (se enmascaran; los SSID sí pueden salir).

Por dentro: los chequeos independientes corren en paralelo con goroutines,
cota de concurrencia (semáforo), contexto con timeout global —al vencer, el
área se declara «sin respuesta» y el programa sale limpio— y resultados en
orden determinista. Todas las rutas del sistema (`/proc`, `/sys`, `/dev`,
PATH, resolvedor DNS y cliente HTTP) son inyectables para los tests.

## Compilar y probar

```sh
go vet ./...
go test -race ./...
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o chaseos-diag .
```

---

# chaseos-diag (English)

Readable Spanish diagnostics for the ChaseOS live session: 🟢🟡🔴 traffic
lights per area plus a plain-language "next step" whenever something is not
green, with no raw English errors. Go standard library only, no
dependencies; static linux/amd64 binary.

```sh
chaseos-diag              # full diagnostics
chaseos-diag red          # network and Wi-Fi only
chaseos-diag exportar     # save the report to mounted removable media
                          # (/media/* or /mnt/chasedata*); never internal disk
chaseos-diag exportar /path/report.txt    # manual path (or a directory)
chaseos-diag ayuda        # help
```

Exit codes: `0` all green · `1` yellow or red present · `2` usage error.
Output is safe to paste into a chat: no passwords, full MAC addresses or
full public IPs (they are masked; SSIDs may appear).

Internally, independent checks run in parallel goroutines with a
concurrency bound (semaphore), a global context timeout — on expiry an area
is reported as "sin respuesta" (no response) and the program exits cleanly —
and deterministic result ordering. All system paths (`/proc`, `/sys`,
`/dev`, PATH, DNS resolver and HTTP client) are injectable for tests.
