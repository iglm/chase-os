# Changelog

## 0.53 — 2026-12-23

- Sin bucle de reinicio: si Chase termina sin configurar, la consola
  espera tu decision en un menu amable; primer arranque con asistente
  en espanol (modelo local, 7api/OpenRouter o solo herramientas).
- Escritorio con identidad Chase Desktop: fondo con Chase, panel
  verde/lima, iconos y lanzadores (Chase Desktop, Archivos, Editor,
  Documentos, Imagenes, Wifi, Ayuda sin internet, Estado, Instalar)
  y bienvenida local que explica sesion RAM y CHASEDATA/ChaseUSB.
- ISO desktop 744.488.960 bytes SHA-256
  `59c1abc9d73463f5d7d4d76f43f2c340ff57654e112608bada13da4f6a17bbdd`;
  terminal 638.582.784 bytes SHA-256
  `b632a8f736776b8e199faaac648d62212f8e194ae2d391e77bbfaafc206bb407`.
  Chase 0.53 precargado. QEMU UEFI/BIOS en verde antes de publicar;
  captura del escritorio como artefacto de la corrida. Prueba de
  Lucas en VirtualBox 64-bit y hardware real: pendientes de confirmar.

## 0.52 — 2026-12-22

- ISO ChaseOS 0.52 publicada (desktop 744.488.960 bytes, SHA-256
  `0e8727cf384256c8fab37b3dedb1c0c81a14bb5d5e4740c5f1c1da9a850ea140`;
  terminal 638.582.784 bytes, SHA-256
  `bb675c44d3e6146ac8bd2c3c6ff89b51500ecda181677b424dc78ec1f04227ea`)
  con Chase 0.52 precargado, incluido su modulo Go de archivos
  `chase archivos`/`chase files` con enumeracion paginada, vista previa
  acotada, ZIP/tar de solo lectura, copia con plan/recibo, cuarentena,
  renombrado con vista previa y busqueda por nombre. Manifiesto,
  `site/latest.json`, pagina y docs sincronizados a 0.52; humo QEMU
  UEFI y BIOS de ambas ISO antes de publicar. Sin AppImage glibc de
  RustyFiles en la ISO Alpine. Sin prueba en hardware real todavia.

## 0.49 — 2026-12-22

- ISO ChaseOS 0.49 publicada (desktop 744.488.960 bytes y terminal
  638.582.784 bytes, con `.sha256` y `latest.json`) con Chase 0.49
  precargado; manifiesto, `site/latest.json`, pagina y docs
  sincronizados a 0.49 el mismo dia. Mejora de campo: wifi real
  (wpa_supplicant, iw, dhcpcd, firmware de portatiles), paquetes de
  diagnostico/rescate/red/editor y alternativas Rust (ripgrep, eza,
  fd, helix, dust, sd), escritorio con mupdf/pcmanfm/feh/mousepad,
  ALSA, Noto y Bluetooth, herramientas propias en Go chaseos-diag
  (goroutines) y chaseos-toon, Rustyard CLI precargada y verificada
  por SHA-256, chase-wifi y chase-bienvenida, guia de prueba en
  hardware real ES/EN y humo QEMU de ambas ISO antes de publicar.
  Sin prueba en hardware real todavia: la primera prueba es la
  compuerta; instalar junto a Windows sigue bloqueado hasta ella.

## 0.39 — 2026-12-21

- ISO ChaseOS 0.39 publicada (desktop y terminal, con `.sha256` y `latest.json`) con Chase 0.39 precargado; manifiesto, `site/latest.json`, pagina y docs sincronizados a 0.39 el mismo dia.

## 0.38 — 2026-12-21

- ISO ChaseOS 0.38 publicada (desktop y terminal, con `.sha256` y `latest.json`) con Chase 0.38 precargado; manifiesto, `site/latest.json`, pagina y docs sincronizados a 0.38 el mismo dia.

## 0.29 — 2026-12-20

- ISO ChaseOS 0.29 publicada (desktop y terminal, con `.sha256` y
  `latest.json`) con Chase 0.29 precargado (ciencia de datos local
  que reclama tambien sin modelo); `manifiesto.env`,
  `site/latest.json`, pagina y docs sincronizados a 0.29 el mismo
  dia. Sin prueba en hardware real.

## 0.28 — 2026-12-20

- ISO ChaseOS 0.28 publicada (desktop y terminal, con `.sha256` y
  `latest.json`) con Chase 0.28 precargado (ciencia de datos local,
  oleada 1); `manifiesto.env`, `site/latest.json`, pagina y docs
  sincronizados a 0.28 el mismo dia. Sin prueba en hardware real.

## Sin publicar — 2026-12-17 (revisión ZIP)

- ISO y docs ya en 0.43.0: `site/latest.json` generado solo desde
  `manifiesto.env` (`scripts/generar-latest.sh`, CI `--check`), página
  leyéndolo con APK fijado y Secure Boot sin asset declarado, tarjeta
  USB imprimible ES/EN e issue kernel etapa 4 como documento ES/EN.
- Persistencia: primera pantalla declara cifrada/sin cifrar/RAM, LUKS
  opcional con `cryptsetup` fijado por SHA-256, escritura atómica con
  sync, verificación de arranque, copia de la última buena con
  SHA-256, carpeta `ChaseUSB/` solo por UUID en medio removible
  (nunca creada en disco interno) y enganche de sincronización al
  reconectar (`chase-sync-reconectar` + if-up.d).

## Sin publicar — 2026-12-17

- Versión sincronizada: `manifiesto.env` (fuente única, fecha
  2026-12-17, caduca 2026-12-24) fija Chase 0.34.0 exacto, verificado
  contra `internal/buildinfo` de Chase; `build-iso.sh` lo lee, lo
  incrusta en la ISO y `--verificar-manifiesto` avisa OBSOLETO si
  venció o si la ISO publicada (0.22.3) no es la versión fijada. La
  ISO descargable sigue siendo 0.22.3 hasta reconstruirla: declarada
  obsoleta, no renombrada.
- Preflight del instalador solo lectura: `chase-install preflight
  [junto|todo] [--exportar plan.txt]` emite plan exportable
  clave=valor con bloqueos por hibernación de Windows, ESP
  ausente/ambigua/pequeña, Windows/CHASEDATA/disco ambiguos,
  BitLocker y espacio; no monta ni escribe (salvo el plan pedido).
- CHASEDATA por UUID + manifiesto, no solo etiqueta: la partición se
  adopta solo si su UUID coincide con `chaseos-manifiesto.env` guardado
  en ella (creado atómico en la primera adopción de partición vacía o
  ya Chase); ambiguo, clon, datos ajenos o sin UUID caen a sesión RAM
  declarada. `CHASEDATA_UUID=<uuid>` fija la exacta.

## Sin publicar — 2026-12-16

- ISO booteable con Chase v0.22.3 precargado (escritorio liviano y
  solo terminal, Alpine 3.25.1 diskless), publicada en
  chase.lucasmateo.cloud/descargas con SHA-256 por archivo. Probada
  en QEMU UEFI/BIOS hasta escritorio y consola; hardware real por
  modelo pendiente. La versión precargada es 0.22.3 fijada, no la
  última de Chase.
- Documentación honesta y cableada: README ES/EN con ISO y Secure
  Boot, avisos llanos de cifrado/BitLocker/Secure Boot en la guía
  USB, licencias de la cadena firmada y enlaces relativos verificados.

- ISO Secure Boot: `scripts/build-iso.sh --secure-boot` (escritorio y
  terminal) con cadena firmada Ubuntu 24.04 LTS — shim 15.8 firmado
  por Microsoft, GRUB 2.12 y kernel 7.0.0-44 firmados por Canonical,
  módulos firmados en el modloop, userspace Alpine intacto. Nace del
  «Secure Boot Violation» real en el PC de Lucas: la ISO normal sigue
  sin firmar porque Alpine no publica artefactos firmados. Probado en
  QEMU/OVMF con Secure Boot y claves Microsoft hasta login (ambas
  ediciones), más UEFI sin Secure Boot y BIOS; la ISO normal falla en
  esa misma prueba (Access Denied) como control negativo. ISOs
  publicadas junto a las normales en chase.lucasmateo.cloud/descargas.
  Límite: la instalación a disco aún no instala la cadena firmada.

- Kernel Rust etapa 3: `ExitBootServices` real, asignador bump propio (arena 64 MiB, comando `asignador` verifica 1 MiB byte a byte), pantalla GOP con fuente 5x7 propia, teclado PS/2 y serial directos; prueba QEMU teclea comandos tras la salida del firmware. Binario 10.240 bytes, cero crates. Alpine sigue producto.

- Kernel Rust etapa 2: sistema de mero terminal interactivo (prompt `chase>`, comandos ayuda/memoria/eco/version/quien/limpiar/reiniciar/apagar), entrada por consola UEFI, prueba QEMU que teclea comandos por serial y exige respuestas reales. Sin escritorio; aún sobre boot services, Alpine sigue producto.

- Vía nativa: nace `kernel-rust/`, semilla de sistema operativo desde cero en Rust (`no_std`, UEFI x86_64, cero crates externos), consola UEFI + serial, mapa de memoria real, prueba QEMU/OVMF con marcador. La ruta Alpine queda intacta como producto vigente.

## 0.1.0 — 2026-12-16

- Nace ChaseOS como repo hermanito de Chase: capa USB mini sistema operativo separada del agente.
- Rootfs Alpine diskless, persistencia CHASEDATA/ChaseUSB, modos chat/telegram/desktop/scheduler/shell.
- Build determinista del apkovl y tests sin hardware.
