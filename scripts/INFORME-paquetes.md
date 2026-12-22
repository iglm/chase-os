# Paquetes adicionales ChaseOS — Alpine v3.25 x86_64 (2026-12-22)

Listas listas para integrar: `base-extra-packages.txt` (139 paquetes, ambas ediciones) y
`desktop-extra-packages.txt` (47 paquetes, solo escritorio), en el mismo formato de las
existentes (`repo archivo.apk sha256`, ordenadas por nombre de archivo). El hueco principal que
cierran es el Wi-Fi en portátiles reales: hoy la ISO solo trae `eth0` por DHCP, sin
`wpa_supplicant`, sin `iw` y sin firmware; con estas listas entran el cliente WPA, `iw`,
`dhcpcd`, la base regulatoria y el firmware de Intel, MediaTek, Qualcomm Atheros, Broadcom y
Realtek, además de diagnóstico/rescate de discos, red completa, terminal en español y las
herramientas Rust de campo que entraron por tamaño razonable.

## Totales y estimación de ISO

| Lista | Paquetes | Suma .apk (campo S) | Instalado (campo I) | De eso, firmware .apk |
|---|---:|---:|---:|---:|
| base-extra | 139 | 280,085,500 B (280.09 MB) | 335,227,665 B (335.23 MB) | 244,519,336 B |
| desktop-extra | 47 | 68,967,133 B (68.97 MB) | 96,582,520 B (96.58 MB) | 48,813,238 B |

Estimación de crecimiento de ISO: el firmware ya viaja comprimido en el .apk (S ≈ I, es
incompresible) y entra casi byte a byte; los binarios se comprimen en el squashfs de forma
parecida a como ya vienen en el .apk, así que la suma S es una estimación razonable, algo
conservadora, del crecimiento. Edición terminal: 407.896.064 B + unos 280.09 MB ≈ 688 MB.
Edición desktop: 450.887.680 B + base-extra descontando los 25 paquetes que ya están en
`desktop-packages.txt` (5,717,819 B) + desktop-extra ≈ 450,89 + 274.37 MB + 68.97 MB ≈ 794 MB.
Con la poda de firmware del build cuantificada más abajo (unos 62 MB sin perder Wi-Fi de
portátil) la desktop quedaría en unos 732 MB. Sigue siendo una ISO de USB, no de CD; si el
tamaño manda, el recorte alternativo está al final de la sección de firmware.

## Método

- Fuentes únicas: los índices oficiales `https://dl-cdn.alpinelinux.org/alpine/v3.25/main/x86_64/APKINDEX.tar.gz`
  y el equivalente de `community`, descargados el 2026-12-22 (6.102 paquetes en main y 22.539 en
  community). No se clonó ni se ejecutó código de ningún repositorio y no se instaló nada en
  esta VM: solo se parseó el índice y se descargaron los .apk elegidos para verificarlos.
- De cada paquete se leyeron los campos P (nombre), V (versión), A (arquitectura), S (tamaño del
  .apk), I (tamaño instalado), D (dependencias), L (licencia) y p (provides).
- Cierre recursivo sobre D: una dependencia con nombre exacto se resuelve por ese paquete; las
  virtuales `so:`, `cmd:` y `pc:` se resuelven buscando quién las declara en su campo p (por
  ejemplo `so:libnl-3.so.200` → `libnl3`, `so:libudev.so.1` → `eudev-libs`, `icu-data=78.3-r0` →
  `icu-data-en`, `mupdf-viewer` → `mupdf-x11` y no `mupdf-gl`, para no arrastrar GL). Ante varios
  proveedores se prefirió, en orden: el ya seleccionado o ya presente en las listas existentes,
  el de nombre exacto, el de main sobre community y el más liviano. Las dependencias con `!`
  (conflictos) se ignoraron como tales y se verificó que ningún elegido conflicta con otro
  elegido. `/bin/sh` se dio por satisfecho por `busybox-binsh`.
- Supuesto declarado: `musl`, `busybox` y `busybox-binsh` ya son la base Alpine (el comentario de
  `base-packages.txt` ya lo dice de musl) y no se repiten en base-extra. Si la edición terminal
  no los trajera, habría que añadirlos: son 3 paquetes conocidos de desktop-packages.txt.
- Descuento de existentes: base-extra se resolvió descontando `base-packages.txt` (va en ambas
  ediciones, así que debe ser autosuficiente para la terminal); desktop-extra se resolvió
  descontando base + desktop + base-extra, por eso no repite nada. Los 25 solapes de
  base-extra contra `desktop-packages.txt` son necesarios en ambas ediciones y están declarados
  en la cabecera de la lista: brotli-libs, c-ares, ca-certificates-bundle, dbus-libs, eudev-libs, hwdata-pci, libcap2, libcurl, libelf, libgcc, libidn2, libintl, libmount, libncursesw, libpsl, libssl3, libstdc++, libunistring, libxml2, ncurses-terminfo-base, nghttp2-libs, pcre2, xz-libs, zlib, zstd-libs. Todos coinciden en versión con lo ya
  presente salvo `eudev-libs` (índice 3.2.15-r1 contra 3.2.15-r0 en desktop; mismo soname
  `libudev.so.1`, extraer el r1 encima es inocuo y de hecho actualiza).
- Verificación en destino: se descargaron los 186 .apk elegidos desde dl-cdn y para cada
  uno el tamaño real del archivo coincide exactamente con el campo S del índice y el sha256 de
  la lista es el del archivo descargado. Sin discrepancias.
- Licencias: se declara el campo L del índice por paquete principal. En conjunto son licencias
  libres compatibles con distribución (GPL, LGPL, MIT, BSD, ISC, Apache-2.0, MPL-2.0, OFL-1.1),
  con tres notas: el firmware va como `custom` (blobs redistribuibles según el WHENCE de
  linux-firmware, no es software libre), `mupdf` es AGPL-3.0-or-later (distribuir el binario sin
  modificar es válido, pero la ISO debería ofrecer el código fuente correspondiente), `eza` es
  EUPL-1.2 y `unzip`/`lsof` figuran como `custom` en el índice.

## Base-extra por grupo

### Wi-Fi y red

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| wpa_supplicant 2.12.2-r0 (main) | Cliente Wi-Fi WPA2/WPA3 (wpa_supplicant, wpa_cli, wpa_passphrase) | 2,022,095 B (2.02 MB) | BSD-3-Clause |
| wpa_supplicant-openrc 2.12.2-r0 (main) | Servicio OpenRC de wpa_supplicant | 3,259 B (0.00 MB) | BSD-3-Clause |
| iw 6.17-r0 (main) | Configuración de interfaces Wi-Fi (iw dev, scan, link) | 102,943 B (0.10 MB) | ISC |
| wireless-regdb 2025.10.07-r0 (main) | Base de datos regulatoria Wi-Fi (canales/potencia por país) | 8,617 B (0.01 MB) | ISC |
| dhcpcd 10.5.2-r1 (main) | Cliente DHCP/DHCPv6 y SLAAC para cualquier interfaz | 172,015 B (0.17 MB) | BSD-2-Clause |
| dhcpcd-openrc 10.5.2-r1 (main) | Servicio OpenRC de dhcpcd | 1,804 B (0.00 MB) | BSD-2-Clause |
| ethtool 7.2-r0 (main) | Diagnóstico de enlace Ethernet (velocidad, dúplex, WoL) | 261,139 B (0.26 MB) | GPL-2.0-only |

### Firmware Wi-Fi/Bluetooth/Ethernet

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| linux-firmware-intel 20261124-r0 (main) | Firmware Intel: iwlwifi (Wi-Fi) e ibt (Bluetooth) y otros | 138,844,685 B (138.84 MB) | custom |
| linux-firmware-mediatek 20261124-r0 (main) | Firmware MediaTek MT7921/7922/7925/7902 (Wi-Fi/Bluetooth) | 38,770,204 B (38.77 MB) | custom |
| linux-firmware-ath10k 20261124-r0 (main) | Firmware Qualcomm Atheros ath10k (QCA6174/9377/988x) | 11,041,226 B (11.04 MB) | custom |
| linux-firmware-ath11k 20261124-r0 (main) | Firmware Qualcomm ath11k (QCA6390/2066, WCN6855/6750) | 25,706,918 B (25.71 MB) | custom |
| linux-firmware-ath9k_htc 20261124-r0 (main) | Firmware Atheros USB ath9k_htc | 62,080 B (0.06 MB) | custom |
| linux-firmware-ath6k 20261124-r0 (main) | Firmware Atheros ath6k (AR600x) | 711,702 B (0.71 MB) | custom |
| linux-firmware-qca 20261124-r0 (main) | Firmware Bluetooth Qualcomm (qca) | 3,082,715 B (3.08 MB) | custom |
| linux-firmware-brcm 20261124-r0 (main) | Firmware Broadcom brcmfmac (BCM43xx) | 8,279,444 B (8.28 MB) | custom |
| linux-firmware-realtek 20261124-r0 (main) | Firmware Realtek (varios) | 19,867 B (0.02 MB) | custom |
| linux-firmware-rtlwifi 20261124-r0 (main) | Firmware Realtek rtlwifi (RTL8188/8192/8723) | 603,075 B (0.60 MB) | custom |
| linux-firmware-rtw88 20261124-r0 (main) | Firmware Realtek rtw88 (RTL8821/8822) | 429,652 B (0.43 MB) | custom |
| linux-firmware-rtw89 20261124-r0 (main) | Firmware Realtek rtw89 (RTL8851/8852 Wi-Fi 6) | 7,068,134 B (7.07 MB) | custom |
| linux-firmware-rtl_bt 20261124-r0 (main) | Firmware Bluetooth Realtek | 868,389 B (0.87 MB) | custom |
| linux-firmware-rtl_nic 20261124-r0 (main) | Firmware Ethernet Realtek (r8169) | 81,021 B (0.08 MB) | custom |
| linux-firmware-amd-ucode 20261124-r0 (main) | Microcódigo CPU AMD | 249,062 B (0.25 MB) | custom |

### Diagnóstico y rescate de discos

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| pciutils 3.15.0-r0 (main) | lspci/setpci: inventario y diagnóstico PCI | 73,118 B (0.07 MB) | GPL-2.0-or-later |
| usbutils 020-r0 (main) | lsusb: inventario USB | 73,679 B (0.07 MB) | GPL-2.0-or-later |
| lsblk 2.42.4-r3 (main) | Árbol de discos y particiones | 54,996 B (0.05 MB) | GPL-2.0-or-later |
| sfdisk 2.42.4-r3 (main) | Particionado scriptable (incluye fdisk vía util-linux-misc) | 34,704 B (0.03 MB) | GPL-1.0-or-later |
| dmesg 2.42.4-r3 (main) | Registro del kernel (diagnóstico de hardware) | 23,916 B (0.02 MB) | GPL-3.0-or-later AND GPL-2.0-or-later AND GPL-2.0-only AND GPL-1.0-only AND LGPL-2.1-or-later AND BSD-1-Clause AND BSD-3-Clause AND BSD-4-Clause-UC AND MIT AND Public-Domain |
| blkid 2.42.4-r3 (main) | Identificación de sistemas de archivos y UUID | 19,561 B (0.02 MB) | LGPL-1.0-only |
| findmnt 2.42.4-r3 (main) | Árbol de montajes | 24,096 B (0.02 MB) | GPL-2.0-or-later |
| wipefs 2.42.4-r3 (main) | Borra firmas de sistemas de archivos (rescate) | 11,866 B (0.01 MB) | GPL-2.0-or-later |
| util-linux-misc 2.42.4-r3 (main) | rfkill, fdisk, hwclock, lsns/lsmem, mkswap, etc. | 720,555 B (0.72 MB) | GPL-3.0-or-later AND GPL-2.0-or-later AND GPL-2.0-only AND GPL-1.0-only AND LGPL-2.1-or-later AND BSD-1-Clause AND BSD-3-Clause AND BSD-4-Clause-UC AND MIT AND Public-Domain |
| smartmontools 7.5-r0 (main) | smartctl: salud SMART de discos SSD/HDD | 589,827 B (0.59 MB) | GPL-2.0-or-later |
| e2fsprogs 1.47.4-r0 (main) | fsck/mkfs ext2/3/4 | 180,196 B (0.18 MB) | GPL-2.0-or-later AND LGPL-2.0-or-later AND BSD-3-Clause AND MIT |
| dosfstools 4.2-r2 (main) | fsck/mkfs FAT (USB, partición EFI) | 71,108 B (0.07 MB) | GPL-3.0-or-later |
| exfatprogs 1.4.5-r0 (community) | fsck/mkfs exFAT (USB/tarjetas modernas) | 228,405 B (0.23 MB) | GPL-2.0-or-later |
| ntfs-3g-progs 2026.11.23-r0 (main) | Herramientas NTFS (ntfsfix, mkntfs, ntfsclone) | 226,041 B (0.23 MB) | GPL-2.0-only |
| ntfs-3g 2026.11.23-r0 (main) | Montaje NTFS lectura/escritura (mount.ntfs) | 97,236 B (0.10 MB) | GPL-2.0-only |
| parted 3.8-r0 (main) | Particionado y redimensión con partprobe | 231,495 B (0.23 MB) | GPL-3.0-or-later |
| gptfdisk 1.0.10-r1 (main) | gdisk/cgdisk/fixparts: rescate de tabla GPT | 258,791 B (0.26 MB) | GPL-2.0-or-later |

### Red y acceso remoto

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| iproute2 7.3.0-r0 (main) | ip, ss, tc, bridge: red moderna completa | 188,779 B (0.19 MB) | GPL-2.0-or-later |
| iputils 20250605-r2 (main) | ping, tracepath, arping, clockdiff | 1,339 B (0.00 MB) | BSD-3-Clause AND GPL-2.0-or-later |
| curl 8.24.0-r0 (main) | Transferencias HTTP/HTTPS y diagnóstico de red | 181,578 B (0.18 MB) | curl |
| ca-certificates 20261020-r0 (main) | update-ca-certificates y certificados fuente Mozilla | 129,344 B (0.13 MB) | MPL-2.0 AND MIT |
| ca-certificates-bundle 20261020-r0 (main) | Bundle /etc/ssl/certs/ca-certificates.crt listo sin scripts | 107,122 B (0.11 MB) | MPL-2.0 AND MIT |
| openssh-client-default 10.6_p2-r0 (main) | Cliente SSH (ssh) por defecto de Alpine | 373,085 B (0.37 MB) | SSH-OpenSSH |
| bind-tools 9.20.30-r1 (main) | dig, host, nslookup, delv: diagnóstico DNS | 228,274 B (0.23 MB) | MPL-2.0 |

### Terminal y editor

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| nano 9.4-r0 (main) | Editor de terminal simple | 163,204 B (0.16 MB) | GPL-3.0-or-later |
| less 710-r0 (main) | Paginador | 108,902 B (0.11 MB) | GPL-3.0-or-later OR BSD-2-Clause |
| tmux 3.8a-r0 (main) | Multiplexor de terminal (sesiones persistentes) | 471,278 B (0.47 MB) | ISC |
| htop 3.5.3-r0 (main) | Monitor de procesos (trae lsof) | 143,073 B (0.14 MB) | GPL-2.0-or-later |
| file 5.48-r0 (main) | Identificación de tipo de archivo (libmagic) | 9,804 B (0.01 MB) | BSD-2-Clause |
| jq 1.8.2-r0 (main) | Procesador JSON en terminal | 155,518 B (0.16 MB) | MIT |
| unzip 6.0-r16 (main) | Descompresión ZIP | 115,817 B (0.12 MB) | custom |
| zip 3.0-r13 (main) | Compresión ZIP | 186,559 B (0.19 MB) | Info-ZIP |

### Español y teclado

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| kbd 2.10.0-r0 (main) | loadkeys/setfont/chvt: teclado y fuente de consola | 190,178 B (0.19 MB) | GPL-2.0-or-later |
| kbd-bkeymaps 2.10.0-r0 (main) | Mapas de teclado binarios, incluido es.bmap.gz | 752,588 B (0.75 MB) | GPL-2.0-or-later |
| font-terminus 4.49.1-r4 (main) | Fuente de consola Terminus legible | 1,204,928 B (1.20 MB) | OFL-1.1 |
| musl-locales 0.1.0-r1 (main) | locale y datos de localización musl | 40,736 B (0.04 MB) | LGPL-3.0-only |
| musl-locales-lang 0.1.0-r1 (main) | Traducciones de musl-locales, incluido es_ES | 15,957 B (0.02 MB) | MIT |

### Herramientas Rust de campo

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| ripgrep 16.0.0-r0 (community) | rg: búsqueda de texto recursiva muy rápida (Rust) | 1,406,080 B (1.41 MB) | MIT OR Unlicense |
| eza 0.23.5-r0 (community) | Listado de archivos moderno con git (Rust) | 689,076 B (0.69 MB) | EUPL-1.2 |
| fd 10.5.1-r0 (community) | Búsqueda de archivos rápida (Rust) | 974,855 B (0.97 MB) | MIT OR Apache-2.0 |
| helix 25.07.1-r3 (community) | hx: editor modal de terminal (Rust, sin gramáticas tree-sitter) | 4,954,740 B (4.95 MB) | MPL-2.0 |
| dust 1.2.7-r0 (community) | Uso de disco por directorio (Rust) | 839,449 B (0.84 MB) | Apache-2.0 |
| sd 1.1.0-r0 (community) | Buscar/reemplazar en archivos, sed simplificado (Rust) | 764,657 B (0.76 MB) | MIT |

Las dependencias del cierre (bibliotecas y subpaquetes como `libnl3`, `bind-libs`, `krb5-libs`,
`libgit2`, `kbd-misc` o los `linux-firmware-dell/hp/lenovo/cypress/synaptics` que arrastran
intel y brcm) están en la lista con su hash; el total de la lista es el de la tabla de totales.

## Desktop-extra por grupo

### Drivers Xorg

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| xf86-video-qxl 0.1.6-r3 (community) | Driver Xorg QXL (máquinas virtuales SPICE) | 74,305 B (0.07 MB) | MIT |
| xf86-video-vmware 13.4.0-r4 (community) | Driver Xorg VMware (máquinas virtuales) | 23,961 B (0.02 MB) | MIT |

### Firmware gráfico

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| linux-firmware-i915 20261124-r0 (main) | Firmware GPU Intel i915 (GuC/HuC) | 9,789,049 B (9.79 MB) | custom |
| linux-firmware-amdgpu 20261124-r0 (main) | Firmware GPU AMD amdgpu | 30,981,875 B (30.98 MB) | custom |
| linux-firmware-radeon 20261124-r0 (main) | Firmware GPU AMD/ATI radeon (depende de amdgpu) | 1,649,837 B (1.65 MB) | custom |
| linux-firmware-xe 20261124-r0 (main) | Firmware GPU Intel Xe (Arc/Lunar Lake) | 5,430,636 B (5.43 MB) | custom |

### Aplicaciones de escritorio

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| mupdf 1.28.5-r1 (community) | Visor PDF/XPS/EPUB liviano (mupdf-x11) | 3,664 B (0.00 MB) | AGPL-3.0-or-later |
| pcmanfm 1.4.0-r0 (community) | Gestor de archivos gráfico (GTK3) | 102,139 B (0.10 MB) | GPL-2.0-or-later |
| feh 3.13.1-r1 (community) | Visor de imágenes liviano (Imlib2) | 421,918 B (0.42 MB) | MIT-feh |
| mousepad 0.7.0-r0 (community) | Editor gráfico simple (Xfce, GTK3) | 188,892 B (0.19 MB) | GPL-2.0-or-later |

### Multimedia liviana

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| alsa-utils 1.2.16-r0 (main) | alsamixer, aplay, arecord, speaker-test (audio ALSA) | 1,222,588 B (1.22 MB) | GPL-2.0-or-later |

### Fuentes

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| font-noto 2026.12.01-r0 (community) | Fuente Noto (cobertura amplia de escrituras y símbolos) | 4,690,671 B (4.69 MB) | OFL-1.1 |

### Bluetooth

| Paquete | Para qué | Tamaño .apk | Licencia (campo L) |
|---|---|---:|---|
| bluez 5.88-r0 (main) | Bluetooth: bluetoothd y bluetoothctl | 1,201,959 B (1.20 MB) | GPL-2.0-or-later AND BSD-2-Clause AND MIT |
| bluez-openrc 5.88-r0 (main) | Servicio OpenRC bluetooth | 1,751 B (0.00 MB) | GPL-2.0-or-later AND BSD-2-Clause AND MIT |

## Alternativas Rust evaluadas (pedido de Lucas vía Rustyard)

Tamaño y licencia de cada una según el índice v3.25; el veredicto pondera utilidad de campo
contra tamaño y redundancia con lo ya elegido.

| Paquete | Tamaño .apk | Instalado | Licencia | Veredicto |
|---|---:|---:|---|---|
| ripgrep 16.0.0-r0 (community) | 1,406,080 B (1.41 MB) | 3,255,344 B | MIT OR Unlicense | dentro (base) |
| eza 0.23.5-r0 (community) | 689,076 B (0.69 MB) | 1,489,968 B | EUPL-1.2 | dentro (base) |
| fd 10.5.1-r0 (community) | 974,855 B (0.97 MB) | 2,267,600 B | MIT OR Apache-2.0 | dentro (base) |
| bat 0.27.0-r0 (community) | 2,860,482 B (2.86 MB) | 5,143,064 B | Apache-2.0 | fuera |
| helix 25.07.1-r3 (community) | 4,954,740 B (4.95 MB) | 11,446,649 B | MPL-2.0 | dentro (base) |
| zellij 0.45.1-r1 (community) | 12,706,240 B (12.71 MB) | 35,985,584 B | MIT | fuera |
| alacritty 0.17.0-r1 (community) | 2,139,339 B (2.14 MB) | 4,893,129 B | Apache-2.0 | fuera |
| typst 0.15.1-r0 (community) | 18,150,051 B (18.15 MB) | 37,281,120 B | Apache-2.0 | fuera |
| uv 0.13.17-r0 (community) | 15,104,710 B (15.10 MB) | 34,186,769 B | Apache-2.0 OR MIT | fuera |
| dust 1.2.7-r0 (community) | 839,449 B (0.84 MB) | 1,955,816 B | Apache-2.0 | dentro (base) |
| duf | — | — | — | no existe en v3.25 |
| procs 0.14.12-r1 (community) | 1,281,307 B (1.28 MB) | 3,240,296 B | MIT | fuera |
| bottom 0.15.0-r0 (community) | 1,473,486 B (1.47 MB) | 3,530,256 B | MIT | fuera |
| gitui 0.28.1-r1 (community) | 3,721,813 B (3.72 MB) | 6,806,288 B | MIT | fuera |
| sd 1.1.0-r0 (community) | 764,657 B (0.76 MB) | 1,786,872 B | MIT | dentro (base) |
| hyperfine 2.0.0-r1 (community) | 463,953 B (0.46 MB) | 936,176 B | Apache-2.0 AND MIT | fuera |

- Dentro: `ripgrep`, `eza`, `fd` y `helix` por prioridad de campo expresa, más `dust` y `sd` por
  livianos y útiles en rescate. Ojo con helix: el paquete trae temas y tutor pero las gramáticas
  tree-sitter van aparte (`helix-tree-sitter-vendor`, 19.341.191 B de .apk y 191.858.530 B
  instalado), así que sin ese paquete helix edita sin resaltado tree-sitter; no se incluyó por
  tamaño instalado desproporcionado.
- `bat` (2,86 MB) fuera por redundancia con `less` y el editor; `procs` y `bottom` fuera porque
  `htop` ya cubre procesos por 0,14 MB; `hyperfine` fuera por nicho (benchmarking, no campo).
- `zellij` (12,71 MB) fuera: `tmux` cubre el multiplexor por 0,47 MB.
- `alacritty` fuera aunque su .apk es de solo 2,14 MB y su cierre declarado es liviano: el
  binario carga `libGL.so`/`libEGL.so` en tiempo de ejecución (verificado en las cadenas del
  binario descargado) y sin mesa no crea contexto OpenGL sobre fbdev/vesa/modesetting sin
  glamor; `xterm` ya está. Meterlo de verdad costaría el cierre mesa+llvm de unos 83 MB.
- `typst` (18,15 MB) y `uv` (15,10 MB) fuera por tamaño en esta tanda: typst es candidato
  natural para una edición editorial de ChaseOS y uv no tiene Python base en la ISO sobre el
  que trabajar sin red. Si la ISO es de USB sin límite práctico, typst es el primero en volver
  (+18,15 MB, Apache-2.0).
- `gitui` (3,72 MB) fuera: sin `git` en la ISO su utilidad queda coja; `lazygit` no se evaluó
  por instrucción expresa (no es Rust). `duf` no existe en Alpine v3.25.

## Firmware: detalle, poda y recorte alternativo

El firmware de base-extra suma 244,519,336 B (244.52 MB), por encima de los ~150 MB de
referencia, y el gráfico de desktop-extra otros 48,813,238 B. No existe
`linux-firmware-atheros` ni `linux-firmware-broadcom` en v3.25: Atheros se reparte en
ath10k/ath11k/ath12k/ath6k/ath9k_htc/qca y Broadcom es `linux-firmware-brcm` (que arrastra
cypress y synaptics). `linux-firmware-intel` solo ya pesa 138.844.685 B porque trae 211
archivos iwlwifi de muchas generaciones (107.580.925 B) más Bluetooth ibt (13.940.805 B) y
otros 17.352.881 B que no son Wi-Fi ni Bluetooth.

Poda recomendada en el paso de extracción del build (verificada sobre el contenido real de los
.apk descargados; no pierde Wi-Fi de portátil y ahorra unos 62 MB):

| Qué podar | Ahorro | Por qué no se pierde |
|---|---:|---|
| `lib/firmware/mediatek/mt7996/` | 21.485.189 B | Wi-Fi 7 de puntos de acceso/router, no de portátil |
| Intel no Wi-Fi/Bluetooth (vsc, ipu, ish, vpu, avs, qat, audio) | 17.352.881 B | Cámara/sensores/aceleradores, no red |
| `linux-firmware-dell/hp/lenovo` completos (ish) | 3.534.543 B | Sensores ISH de esos fabricantes, no red |
| ath11k IPQ8074/IPQ6018/IPQ5018/QCN9074 | 8.759.967 B | SoC de router/punto de acceso |
| ath10k WCN3990 | 5.412.930 B | Móvil/Chromebook, no portátil x86_64 típico |
| `linux-firmware-cypress` completo | 5.091.012 B | Chips CYW de sistemas embebidos |

Poda no recomendada: dejar solo la última versión ucode por familia iwlwifi ahorraría
87.839.462 B, pero el driver del kernel pide un rango de API concreto por dispositivo y si solo
queda una versión más nueva que la que el kernel soporta, el Wi-Fi Intel muere; solo con prueba
por familia en hardware real.

Recorte alternativo si el tamaño manda sobre la cobertura (sin poda en el build): quitar
`linux-firmware-mediatek` (−38.770.204 B) y `linux-firmware-ath11k` (−25.706.918 B) deja el
firmware de base en unos 180 MB pero pierde el Wi-Fi MediaTek MT7921/7922, muy común en
portátiles AMD recientes, y el Qualcomm QCA6390/2066. Quitar además brcm+cypress+synaptics
(−13.446.063 B) y ath10k (−11.041.226 B) lo deja en unos 155 MB perdiendo Broadcom y el
QCA6174/9377 de portátiles 2016-2020. La alternativa inversa, quitar Intel (−142.379.228 B con
sus dependencias) y quedarse con todo lo demás, deja el firmware en unos 102 MB pero mata el
Wi-Fi más común de todos; no se recomienda. Fuera de las listas quedan también
`linux-firmware-ath12k` (16.690.901 B, Wi-Fi 7 aún raro en portátil), `linux-firmware-nvidia`
(109.074.669 B), `linux-firmware-mrvl` (81.408.718 B), `linux-firmware-other` (5.894.383 B),
`linux-firmware-ti-connectivity` (5.204.086 B) e `intel-ucode` (16.580.203 B, el microcódigo
Intel solo sirve cargado temprano desde el initramfs, no extraído en la raíz).

## Qué quedó fuera y por qué (resto)

- Drivers gráficos `xf86-video-intel`, `-amdgpu`, `-nouveau` y `-ati`: existen en community y el
  .apk de cada uno es chico (60-676 KB), pero los cuatro dependen de `mesa-dri-gallium`, que
  arrastra `mesa` (14.345.104 B) y `llvm23-libs` (66.237.121 B): el cierre marginal de cualquiera
  de ellos sobre lo ya presente es de unos 82,6-83,3 MB de .apk y unos 240 MB instalado. No
  hacen falta para tener imagen: el driver `modesetting` ya viene dentro de `xorg-server`
  (verificado: `usr/lib/xorg/modules/drivers/modesetting_drv.so` en el .apk ya presente) y
  fbdev/vesa ya están como respaldo; lo que sí faltaba era el firmware gráfico, que entra en
  desktop-extra. Riesgo asociado: sin mesa, modesetting debe trabajar sin glamor (shadowfb);
  conviene confirmarlo en la prueba de hardware de hoy mirando qué driver carga Xorg.
- `mpv`: cierre marginal de 132.504.826 B (ffmpeg, mesa, llvm, pipewire, pulse). Fuera;
  `alsa-utils` cubre audio y diagnóstico por 1,22 MB.
- Visor de imágenes: `feh` (421.918 B) gana a `eog` (cierre marginal 1.539.247 B) y a `geeqie`
  (cierre marginal de 140.237.074 B por GTK4/gstreamer/mesa). Editor gráfico: `mousepad` gana a
  `geany` con el mismo costo .apk de cierre (4.631.985 B contra 4.633.792 B) pero menos
  instalado (15,9 MB contra 22,4 MB) y más simple para cualquier oficio; geany queda como
  alternativa si se quiere un IDE liviano.
- `font-dejavu` (5.394.038 B) fuera por redundancia con Liberation ya presente y Noto entrante;
  `font-noto-cjk` (75.053.187 B) y `font-noto-extra` (81.570.843 B) fuera por tamaño.
- `util-linux` a secas es un metapaquete vacío en v3.25 (1.540 B, sin dependencias): por eso
  entran sus subpaquetes sueltos (`lsblk`, `sfdisk`, `dmesg`, `blkid`, `findmnt`, `wipefs`,
  `util-linux-misc`, que es quien trae `rfkill` y `fdisk`). `openssh-client` no existe como
  paquete: es virtual y lo provee `openssh-client-default`, que es el que entra.
- Sin NetworkManager ni iwd: `wpa_supplicant` + `dhcpcd` + `iw` es el conjunto pedido y el más
  liviano; iwd (1.029.542 B) queda como alternativa si se prefiere su CLI, pero exige dbus
  también en la edición terminal.

## Riesgos: la ISO extrae contenido y no corre scripts

Se revisaron los scripts de instalación de los 186 .apk elegidos. Solo ocho paquetes traen
scripts o triggers, y estos son los efectos que el build o el arranque deben reproducir a mano:

- Usuarios y grupos que no se crean: `dhcpcd` (.pre-install crea usuario/grupo `dhcpcd`) y
  `wpa_supplicant` (.pre-install crea usuario/grupo `wpa_supplicant`). Hay que asentarlos en
  `/etc/passwd` y `/etc/group` de la imagen (y la propiedad de `/var/lib/dhcpcd`), o los
  servicios fallarán al bajar privilegios. El init de wpa_supplicant de esta versión aún corre
  como root por defecto y avisa de que tras 3.25 pasará a usuario dedicado.
- Servicios OpenRC que hay que activar a mano (`rc-update add` o enlaces en `/etc/runlevels`):
  `wpa_supplicant`, `dhcpcd` y `bluetooth` (desktop). Sus scripts ya vienen en los paquetes
  `-openrc` incluidos. Ojo con la convivencia: hoy `/etc/network/interfaces` levanta `eth0` por
  DHCP; si dhcpcd también gestiona eth0 habrá doble cliente, así que el integrador debe decidir
  un solo dueño por interfaz (recomendado: dhcpcd para todo y retirar el auto de eth0, o dhcpcd
  solo para la Wi-Fi con `-i wlan0` vía conf.d).
- Configuración que no existe y hay que crear: `wpa_supplicant` no trae
  `/etc/wpa_supplicant/wpa_supplicant.conf` (solo `wpa_cli.sh`); sin ese archivo el servicio
  arranca con interfaz dbus, que en la edición terminal no tiene demonio dbus (solo entra
  `dbus-libs` como dependencia), así que en terminal el camino es archivo de configuración +
  `wpa_cli`/`wpa_passphrase`, y en desktop también funciona por dbus. El conf.d trae
  `wpa_supplicant_args` vacío y el init detecta la primera interfaz con `phy80211`.
- Trigger de certificados no corrido: `ca-certificates` actualizaría los enlaces hash de
  `/etc/ssl/certs` con `update-ca-certificates`; no hace falta para que curl/ssh validen porque
  `ca-certificates-bundle` ya trae `/etc/ssl/certs/ca-certificates.crt` y `/etc/ssl/cert.pem`
  listos, pero si alguien corre update-ca-certificates a mano debe saber que regenera desde
  `/usr/share/ca-certificates`.
- Trigger de escritorio no corrido: `desktop-file-utils` correría `update-desktop-database`
  sobre `/usr/share/applications`; sin eso, las asociaciones .desktop de pcmanfm/mousepad/feh/
  mupdf pueden no aparecer hasta correrlo en el build o al primer arranque. Igual con la caché
  de fuentes: `font-noto` no trae script y el trigger de fontconfig no se corre, así que
  conviene `fc-cache` en el build o asumir un primer arranque de aplicaciones gráficas lento
  mientras fontconfig escanea. Lo mismo aplica a la caché de iconos y a `shared-mime-info`
  (ya presente en desktop) para los tipos MIME nuevos.
- `iproute2` .post-install borra el enlace `/bin/ip` de busybox si apunta a busybox: según el
  orden de extracción, `/bin/ip` puede quedar tapando al `ip` real de `/sbin/ip`; el build
  debería borrar ese enlace o asegurar el PATH.
- Scripts inocuos que no se pierden nada por no correr: el aviso de gramáticas de `helix`, el
  aviso de `icu-data-en` (solo trae datos en inglés: la corrección/hifenación en español de
  mousepad queda limitada; `icu-data-full` pesaría 12.731.160 B) y los .post-upgrade de
  `dhcpcd` y `util-linux-misc`, que solo migran o avisan en actualizaciones.
- `bluez` necesita el demonio dbus (presente en desktop) y el servicio `bluetooth` activado;
  el firmware Bluetooth ya entra por base-extra (ibt de Intel, rtl_bt, qca, el de MediaTek).
  Sin agente de emparejamiento gráfico, el emparejamiento se hace con `bluetoothctl`.
- Audio: `alsa-utils` no necesita servicio, pero el usuario debe poder abrir `/dev/snd/*`
  (grupo `audio` o permisos de eudev) y `alsactl` guarda el estado en `/var/lib/alsa`, que en
  un live sin persistencia se pierde al apagar.
- Teclado en español: `kbd-bkeymaps` trae `es.bmap.gz`, pero nada lo carga solo; el arranque
  debe correr `loadkeys es` y, si se quiere, `setfont` con una Terminus. En Xorg el mapa lo
  manda `setxkbmap es`, ya presente en desktop.
- Firmware y kernel: el kernel carga el firmware desde `/lib/firmware` sin ayuda de udev, pero
  el módulo del Wi-Fi debe existir en el kernel de la ISO y no estar bloqueado por rfkill
  (`rfkill list`/`rfkill unblock wifi`, ahora disponible vía util-linux-misc). Si el kernel
  lleva los módulos Wi-Fi como `=m`, hacen falta también en el initramfs o cargarlos tras el
  arranque con `modprobe`; eso no lo resuelven estas listas.

## Verificación del cierre

- Sin repetidos dentro de cada lista y sin solape de desktop-extra contra base, desktop ni
  base-extra; el único solape declarado es el de base-extra contra desktop (necesario en ambas
  ediciones), detallado arriba.
- Ninguna dependencia quedó sin resolver y ningún proveedor elegido conflicta con otro elegido.
- Los 186 .apk se descargaron y su tamaño real coincide con el campo S del índice en todos
  los casos; los sha256 de las listas son los de esos archivos.
- No se tocó el clon `chase-os`: solo se leyeron en texto sus dos listas existentes.
