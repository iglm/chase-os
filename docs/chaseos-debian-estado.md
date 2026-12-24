# ChaseOS Debian: estado verificable (M-386)

Autor: Lucas Mateo Tabares Franco · Licencia MIT

Base: Debian trixie live (live-build), escritorio Xfce en español
(es_CO.UTF-8), teclado latinoamericano (latam) por defecto en consola,
X11 y lightdm, zona America/Bogota. Guía de grabación con Rufus y
Secure Boot en HP (F9 menú de arranque, F10 configuración):
[instalar-usb-rufus-secure-boot.md](instalar-usb-rufus-secure-boot.md),
y dentro de la ISO la ayuda visual `/usr/share/chaseos/ayuda.html`.

Incluido y verificable en la ISO (el workflow `release-debian.yml`
comprueba el contenido del squashfs y el arranque en QEMU UEFI con
aserciones; si no llega al escritorio, no se publica):

- Chase fijado por versión (ver `manifiesto.env`), descargado como
  `chase-linux-amd64.tar.gz` de su release real y verificado contra
  la huella SHA-256 fijada en el repo (pin en el hook y en
  `manifiesto.env`, no en el `SHA256SUMS.txt` de la misma release);
  el hook comprueba `chase --version` y `chase doctor`, y la
  construcción falla si no coinciden. La ISO se construye con
  `--security true` y espejos `https://deb.debian.org` (parches de
  seguridad de trixie incluidos).
- Go (`golang-go`) con gcc, g++, make, git, ca-certificates,
  pkg-config y librerías de compilación preinstalados; el hook compila
  un programa Go de prueba dentro de la imagen.
- Asistente gráfico de primer arranque en español (zenity, sin
  terminal): saluda, ofrece conectar el WiFi con NetworkManager
  (lista de redes y clave oculta) antes que la API, verifica internet
  y luego ofrece modelo local, API en la nube o solo herramientas.
  `chase-wifi` usa nmcli (ya no el script Alpine de iw/dhcpcd).
- Persistencia USB: el arranque lleva `persistence`; si la USB tiene
  una partición `persistence` con `persistence.conf` (`/ union`), los
  cambios se guardan. Sin esa partición la sesión es de prueba.
- Instalador gráfico Calamares con ajustes de Debian y lanzador en el
  escritorio; cifrado opcional del disco durante la instalación y de
  disco con LUKS durante la instalación; Discos de GNOME no va
  precargado (se puede instalar desde Synaptic).
- Drivers amplios: firmware WiFi (iwlwifi, realtek, atheros,
  brcm80211, misc-nonfree, linux), microcódigo Intel/AMD y vídeo
  (intel, nouveau, amdgpu y xserver-xorg-video-all). Incluye
  `shim-signed` y `grub-efi-amd64-signed` de Debian, pero el arranque
  con Secure Boot activado NO está verificado todavía y
  `site/latest.json` lo declara (`secureboot_asset: false`): la guía
  de Rufus/HP explica desactivarlo hasta probarlo en QEMU/hardware.
- Drivers precargados con licencias verificadas una por una en
  [drivers-licencias.md](drivers-licencias.md): firmware WiFi/vídeo/
  audio privativo redistribuible de non-free-firmware, Mesa y vídeo
  libre, impresora básica funcional (CUPS, Gutenprint, foo2zjs,
  escáner SANE/AirScan; sin HPLIP, Foomatic ni printer-driver-all).
  El driver privativo completo de NVIDIA no va
  en la ISO y se declara el porqué.
- Chase Desktop preinstalado: autostart gráfico que abre la interfaz
  local de Chase en el navegador, sin terminal.
- Modelo local tipo Llama configurado: motor llama.cpp (MIT) y modelo
  Qwen2.5 GGUF (Apache-2.0) con descarga guiada verificada por
  SHA-256 desde el asistente o el Centro; no precargado por tamaño,
  declarado sin fingir.
- Centro ChaseOS gráfico: WiFi, configuración, instalador, tienda ligera de
  aplicaciones en español (Synaptic), respaldo de la carpeta
  personal (rsync gráfico; sin Deja Dup ni Timeshift), actualización de Chase
  reversible con respaldo y verificación SHA-256
  (`chase-actualizar --revertir`), accesibilidad (letra grande, Orca,
  Onboard), cifrado/discos, persistencia, ayuda visual y recuperación.

Declarado con honestidad: la tienda es Synaptic sobre los
repositorios de Debian (no GNOME Software ni una tienda propia); el catálogo de skills
con licencias permisivas vive dentro de Chase. La persistencia
necesita que la partición exista en la USB (Rufus puede crearla al
grabar); la ISO no la crea sola en una USB ya grabada. Nada se anuncia
como probado en hardware real hasta la prueba de Lucas en su equipo.

## ISO liviana (corrección de Lucas, 2026-12-23 19:26)

Sin modelo precargado y sin runtime de modelo en la ISO: el asistente
detecta el equipo y sugiere el modelo local descargable según RAM/CPU
(con tamaño y huella SHA-256) o pegar una API. Sin LibreOffice
(fuera task-spanish-desktop que lo arrastraba), sin GNOME Software
(tienda ligera Synaptic), sin printer-driver-all ni Foomatic completo
(CUPS básico funcional: Gutenprint, foo2zjs, escáner AirScan; sin HPLIP),
sin Timeshift ni metapaquetes de firmware que inflan (firmware
específico WiFi/vídeo/audio sí va). Navegador: Firefox ESR en español,
elegido por ligero, seguro y con paquete de idioma; Chromium pesaba
más y sin ventaja clara. Básico funcional con drivers, Live USB con
persistencia e instalable a disco con Calamares.

## Fuentes de modelo (Lucas, 2026-12-23 19:27)

El asistente gráfico y el Centro dejan elegir la fuente del modelo:
automático según RAM/CPU/GPU detectados, Hugging Face GGUF con
descarga verificada por SHA-256 (motor llama.cpp), Ollama si ya está
instalado y corriendo en el equipo, o API pegando la clave. Sin
modelo precargado: la ISO sigue liviana. Chase aporta las manos con
sus herramientas locales (goroutines y scripts a 0 tokens), así que
el modelo no necesita capacidades agénticas propias: solo piensa.

## Recorte Puppy-style, RAM baja (Lucas, 2026-12-23 19:34)

Xfce mínimo en español, servicios mínimos, sin LibreOffice ni modelo
precargado, Firefox ESR liviano, drivers básicos funcionales e
impresora básica (CUPS, Gutenprint, foo2zjs, escáner AirScan; fuera
HPLIP completo, GNOME Disks, Deja Dup, Mesa Vulkan y utilidades no
esenciales; respaldo con rsync gráfico). Go va preinstalado por orden
expresa anterior de Lucas: es el toolchain completo y su peso va
declarado dentro del tamaño total de la ISO; si algún día manda
recortarlo, pasará a opción instalable verificada desde la tienda.
Meta de RAM baja: escritorio listo con la mayor memoria disponible
posible en equipos modestos; el arranque en QEMU (4 GB) mide y
publica `ram_disponible_mb` en el marcador CHASEOS_LISTO, y esa
medición real es la que se reporta, sin cifras inventadas.

## Servicios en vivo y auditoría 2026-12-23 (M-392)

En modo vivo solo arrancan por defecto NetworkManager, LightDM, CUPS
(impresora local) y los servicios propios de ChaseOS. El
descubrimiento de impresoras en red (`cups-browsed`, `avahi-daemon`)
y Bluetooth (`bluetooth`) quedan desactivados por defecto en redes
ajenas; se activan con
`sudo systemctl enable --now cups-browsed avahi-daemon bluetooth`.
Estos cambios entran en la próxima ISO que se construya; la ISO
publicada vigente es la que declara `manifiesto.env`/`site/latest.json`.
