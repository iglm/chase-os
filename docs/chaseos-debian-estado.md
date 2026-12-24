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
  `SHA256SUMS.txt` en tiempo de construcción; el hook comprueba
  `chase --version` y `chase doctor`, y la construcción falla si no
  coinciden. Cuando Chase publique una versión nueva (v0.57 ya publicado y fijado en esta ISO).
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
  USB/particiones con Discos de GNOME (LUKS).
- Drivers amplios: firmware WiFi (iwlwifi, realtek, atheros,
  brcm80211, misc-nonfree, linux), microcódigo Intel/AMD y vídeo
  (intel, nouveau, amdgpu y xserver-xorg-video-all). Arranque seguro
  firmado con shim de Debian.
- Drivers precargados con licencias verificadas una por una en
  [drivers-licencias.md](drivers-licencias.md): firmware WiFi/vídeo/
  audio privativo redistribuible de non-free-firmware, Mesa y vídeo
  libre, impresoras completo (CUPS, HPLIP, Gutenprint, Foomatic,
  escáner SANE/AirScan). El driver privativo completo de NVIDIA no va
  en la ISO y se declara el porqué.
- Chase Desktop preinstalado: autostart gráfico que abre la interfaz
  local de Chase en el navegador, sin terminal.
- Modelo local tipo Llama configurado: motor llama.cpp (MIT) y modelo
  Qwen2.5 GGUF (Apache-2.0) con descarga guiada verificada por
  SHA-256 desde el asistente o el Centro; no precargado por tamaño,
  declarado sin fingir.
- Centro ChaseOS gráfico: WiFi, configuración, instalador, tienda ligera de
  aplicaciones en español (Synaptic), respaldo de la carpeta
  personal (Deja Dup, rsync, Timeshift), actualización de Chase
  reversible con respaldo y verificación SHA-256
  (`chase-actualizar --revertir`), accesibilidad (letra grande, Orca,
  Onboard), cifrado/discos, persistencia, ayuda visual y recuperación.

Declarado con honestidad: la tienda es GNOME Software sobre los
repositorios de Debian (no una tienda propia); el catálogo de skills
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
(CUPS básico funcional: HPLIP, Gutenprint, foo2zjs, escáner AirScan),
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
