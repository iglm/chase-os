# ChaseOS en ISO booteable — grabar en USB, probar en vivo e instalar

[Español](iso-booteable.md) · [English](iso-booteable.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT · 2026-12-16

> ✅ **ISO publicada vigente (2026-12-23):** `chaseos-0.63-debian-x86_64.iso`
> trae Chase v0.63 precargado y coincide con `manifiesto.env` (caduca
> 2026-12-30), en la [release ChaseOS v0.63-debian](https://github.com/iglm/chase-os/releases/tag/v0.63-debian).
> El agente suelto vigente es Chase v0.63: declarado sin maquillar, la
> ISO reconstruida fijando esa versión, desfase cerrado. Construida y publicada por CI con
> arranque verificado en QEMU UEFI; la prueba de esta ISO en hardware
> real y VirtualBox sigue pendiente. No viene asset firmado: si el PC
> exige Secure Boot, la guía Rufus de la vitrina explica desactivarlo
> (en HP, Esc+F10 y luego Esc+F9).

La ISO de ChaseOS es **el instalador que se enchufa**: la grabas en una
USB, arrancas el computador desde esa USB y ChaseOS aparece funcionando
en modo live, sin tocar el disco interno. Desde ahí decides: seguir
probando, instalar al ladito de Windows o instalar tomando todo el
disco. Es la misma experiencia de la [guía USB](guia-usb.md) y del
[live e instalador](live-e-instalador.md), pero en un solo archivo
listo para grabar, sin armar la USB a mano.

| Archivo | Qué es |
|---|---|
| `chaseos-0.63-debian-x86_64.iso` | **ISO Debian liviana estilo Puppy** (la única recomendada, 1.693.808.640 bytes): arranca en vivo a Xfce en español con Chase v0.63 visible, teclado latinoamericano, WiFi gráfico y Go preinstalado, sin modelo precargado y sin LibreOffice; no hay edición solo terminal en esta release |
| `*.iso.sha256` | Huella SHA-256 de cada ISO para verificar que la descarga llegó íntegra |

Es booteable UEFI y BIOS (PC Intel/AMD 64 bits), base Debian trixie
live liviana estilo Puppy + Chase v0.63 precargado, Go preinstalado,
WiFi gráfico y teclado latinoamericano, sin modelo precargado y sin
LibreOffice. **Si tu PC muestra «Secure Boot
Violation» con la ISO normal, construye en local la variante
`-secureboot`** (sección 6; no viene en la release v0.63-debian): trae la
cadena firmada estándar de Linux (shim firmado por Microsoft → GRUB
firmado por Canonical → kernel Ubuntu 7.0.0-44 firmado por Canonical,
con módulos firmados) y arranca con Secure Boot activado, sin
desactivar nada ni registrar claves a mano. El sistema que ves sigue
siendo ChaseOS sobre Alpine; solo cambian el cargador y el kernel. **RAM honesta:** escritorio
liviano desde 2 GB (recomendado 4 GB si además descargas un modelo
local); solo terminal desde 1 GB.

Necesitas una USB de **8 GB o más** (la ISO pesa 1.693.808.640 bytes; 8 GB o más si además guardarás tu
persistencia en la misma USB). **Grabar la ISO borra todo el contenido
de la USB**: respalda antes lo que tenga.

## 1. Verificar la descarga (SHA-256)

Antes de grabar, comprueba que el archivo es exactamente el publicado:

- **Windows (PowerShell):**
  `Get-FileHash .\chaseos-0.63-debian-x86_64.iso -Algorithm SHA256`
- **Linux:** `sha256sum -c chaseos-0.63-debian-x86_64.iso.sha256`
- **macOS:** `shasum -a 256 chaseos-0.63-debian-x86_64.iso`

El resultado debe coincidir carácter por carácter con el `.sha256`
publicado junto a la ISO. Si no coincide, no grabes: vuelve a descargar.

## 2. Grabar la ISO en la USB

### Windows — Rufus (recomendado) o balenaEtcher

1. Abre [Rufus](https://rufus.ie) (no requiere instalación) o
   [balenaEtcher](https://etcher.balena.io).
2. Elige la USB correcta — revisa dos veces la letra y el tamaño,
   porque se borra completa.
3. Selecciona `chaseos-0.63-debian-x86_64.iso` y sigue la guía Rufus
   paso a paso de la vitrina (USB de 8 GB o más, MBR, BIOS o UEFI,
   FAT32, EMPEZAR, PREPARADO): https://chase.lucasmateo.cloud/#usb-rufus
4. Graba y espera a que termine y verifique.

### Linux — dd o Ventoy

Con `dd` (sustituye `/dev/sdX` por tu USB, verifícala con `lsblk`):

```sh
sudo dd if=chaseos-0.63-debian-x86_64.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

O con [Ventoy](https://www.ventoy.net): instala Ventoy en la USB una
sola vez y después solo copias el archivo `.iso` a la partición de
Ventoy; al arrancar eliges ChaseOS en el menú. Ventoy además te deja
guardar otros archivos en la misma USB.

### macOS — balenaEtcher o dd

Usa balenaEtcher igual que en Windows, o por terminal:
`diskutil list` para identificar la USB (por ejemplo `/dev/disk4`),
`diskutil unmountDisk /dev/disk4` y luego
`sudo dd if=chaseos-0.63-debian-x86_64.iso of=/dev/rdisk4 bs=4m`.

## 3. Arrancar desde la USB y probar en vivo

1. Apaga el computador, enchufa la USB y enciéndelo abriendo el menú de
   arranque del fabricante (suele ser `F12`, `F8`, `Esc` o `F2` según
   la marca; elige la entrada **UEFI** de tu USB si aparecen dos).
2. Elige la entrada de arranque de la USB. Si el PC dice «Secure Boot
   Violation», la ISO normal no va firmada: sigue la guía Rufus y
   Secure Boot de la vitrina (en HP, Esc+F10 para desactivar el
   arranque seguro y Esc+F9 para arrancar desde la USB).
3. ChaseOS arranca en vivo sobre Debian liviano estilo Puppy, sin
   tocar el disco interno ni Windows: escritorio Xfce en español,
   teclado latinoamericano por defecto, WiFi gráfico con asistente en
   ventanas (primero internet, después el modelo), Go preinstalado y
   Chase v0.63 precargado y visible. Sin modelo precargado y sin
   LibreOffice, para pesar poco en equipos humildes.
4. Primera vez: el asistente gráfico te deja escoger la fuente del
   modelo (Hugging Face, Ollama, API o automático según el equipo, en
   el agente suelto Chase v0.63; la ISO trae Chase v0.63). No pegues
   claves en chats ni repos; quedan guardadas en tu USB.

**Persistencia.** Tu configuración y tu cerebro viven fuera de la RAM:
en una partición etiquetada `CHASEDATA` si existe, o en una carpeta
`ChaseUSB/` escribible. Si grabaste con `dd`/Rufus modo DD, la USB
queda como imagen de solo lectura: la sesión live funciona en RAM y
**se pierde al apagar** (ChaseOS te lo avisa en pantalla). Para
persistencia en la misma USB, crea después una partición adicional
etiquetada `CHASEDATA` en el espacio libre (ext4, o exFAT si quieres
leerla desde Windows/macOS), o usa Ventoy y una segunda USB/partición
`CHASEDATA`. Trátala como llave: ahí van tus claves en
`config/chase.env`.

Volver a consola: en el menú del escritorio, **«Salir del escritorio»**
te deja en la consola Chase; `Ctrl+Alt+F2` abre la consola de rescate
`tty2` sin cerrar el escritorio (`Ctrl+Alt+F1` regresa). `tty3` y el
puerto serial `ttyS0` también quedan de rescate/diagnóstico. Si el
escritorio no puede arrancar en un equipo, ChaseOS cae solo a la
consola Chase en vez de dejar pantalla muerta, y la opción «solo
terminal» del menú de arranque siempre está ahí. Red cableada por
DHCP arranca sola; el Wi-Fi depende del chip y su firmware (ver
límites). Teclado latinoamericano por defecto.

## 4. Instalar: las tres opciones

Desde el escritorio, clic derecho → **Instalar ChaseOS** (abre
`chase-install` en una terminal; es el mismo contrato del botón
**Instalar ChaseOS** de `chase desktop`). O desde cualquier consola:

```sh
chase-install
```

Por defecto **solo detecta y muestra el plan verificado; no escribe
nada**. Las tres opciones son las del contrato de siempre:

1. **Probar sin instalar.** Seguir en vivo desde la USB. Nada se
   escribe en el disco.
2. **Instalar al ladito de Windows (arranque dual).** Windows se
   conserva intacto y al encender eliges Windows o ChaseOS. Solo se
   instala en espacio libre **sin asignar** de 16 GB o más; ChaseOS
   **nunca encoge la partición de Windows por su cuenta**. Si no hay
   espacio, reduce el volumen desde el propio Windows (Administración
   de discos), reinicia Windows una vez y vuelve a arrancar la USB.
   Si usas BitLocker, ten tu clave de recuperación a mano: ChaseOS no
   la pide ni la guarda.
3. **Instalar tomando todo el disco.** Para PCs viejos dedicados:
   borra el disco elegido, con confirmación escrita explícita.

Frenos de seguridad: respaldo primero, plan antes que escritura, y la
escritura real exige root, activación explícita y frase de
confirmación escrita. **La escritura junto a Windows sigue bloqueada
hasta probarla en hardware real con respaldo**; en esta ISO el
instalador detecta, planea y explica, y declara ese límite en vez de
prometer lo no probado.

## 5. Límites honestos

- **Probado en QEMU** (UEFI/OVMF y BIOS) hasta el escritorio liviano
  con Chase visible y hasta la consola en la edición terminal;
  **hardware real pendiente**: cada portátil puede variar en arranque,
  GPU, red y energía. La primera prueba en un equipo concreto es
  arrancar la USB y confirmar escritorio, red y persistencia tras
  reiniciar. El escritorio va sin aceleración GL (driver modesetting
  con aceleración desactivada, fbdev/vesa de respaldo): suficiente
  para Chase, no para video pesado ni juegos.
- **Navegador liviano:** NetSurf es muy ligero pero su JavaScript es
  parcial; si alguna parte de la interfaz Chase Desktop no responde
  en él, el chat de Chase en la terminal del escritorio es la ruta
  completa y confiable, y `chase desktop` sigue sirviendo en
  `127.0.0.1:8765` para cualquier navegador que instales.
- **Secure Boot:** la ISO normal no va firmada (Alpine no publica
  shim/GRUB/kernel firmados) y un PC con Secure Boot activado la
  rechaza con «Secure Boot Violation». Para esos equipos está la
  variante `-secureboot` construida en local (no es asset de la
  release v0.63-debian): cadena firmada de Ubuntu 24.04
  LTS (shim-signed 1.58+15.8-0ubuntu1 firmado por Microsoft UEFI CA
  2011, grub-efi-amd64-signed 1.202.5+2.12-1ubuntu7.3 y kernel
  7.0.0-44-generic firmados por Canonical), probada en QEMU/OVMF con
  Secure Boot y claves Microsoft hasta el login en ambas ediciones,
  además de UEFI sin Secure Boot y BIOS. **Límite honesto:** eso cubre
  el arranque live desde USB; la instalación a disco todavía no
  instala esta cadena firmada, así que el sistema instalado aún no
  promete arranque con Secure Boot. Y la prueba en hardware real de
  cada modelo sigue pendiente: si tu PC aún así lo bloquea, cuéntanos
  marca/modelo y el mensaje exacto antes de desactivar nada.
- **Wi-Fi chip por chip:** la red cableada es la ruta confiable. El
  Wi-Fi depende del chip, del firmware incluido en Alpine y de
  configurar `wpa_supplicant`; no se promete en cualquier portátil.
- **Solo x86_64** (Intel/AMD). ARM, Raspberry Pi y Apple Silicon
  arrancando desde USB quedan fuera de esta ISO.
- Sin persistencia `CHASEDATA`, la sesión live es temporal en RAM.
- **Licencias:** ChaseOS es MIT (autor: Lucas Mateo Tabares Franco).
  La base es la ISO oficial de Alpine Linux sin modificar sus paquetes
  (kernel Linux y BusyBox GPL-2.0, musl MIT, otros por paquete); solo
  se agregó la capa `chaseusb.apkovl.tar.gz` y el menú de arranque.
  Distribuir la ISO exige cumplir esas licencias: avisos y oferta del
  código fuente correspondiente (Alpine: https://alpinelinux.org).

## 6. Construir la ISO desde el código

```sh
scripts/build-iso.sh                       # edicion escritorio liviano
scripts/build-iso.sh --edition terminal    # edicion solo terminal
scripts/build-iso.sh --secure-boot         # escritorio con Secure Boot
scripts/build-iso.sh --edition terminal --secure-boot
scripts/build-iso.sh --test-qemu chaseos-0.63-debian-x86_64.iso
scripts/build-iso.sh --test-qemu-secureboot chaseos-0.63-debian-secureboot-x86_64.iso
```

El script lee el manifiesto (base Debian, pin Chase v0.63; la ISO publicada trae Chase v0.63) de `manifiesto.env`
(fuente única con fecha y caducidad) y los fija por versión y SHA-256,
reconstruye el apkovl desde `rootfs/` (incluye `chase-install`) con el
binario Chase verificado de la release; la edición escritorio suma los
paquetes Alpine fijados en `scripts/desktop-packages.txt` y la capa
`rootfs-desktop/` (sesión Openbox). Genera una ISO híbrida BIOS+UEFI
con `xorriso`, espejo de la ISO oficial de Alpine. Con `--secure-boot`
descarga además los paquetes firmados vigentes de Ubuntu 24.04 LTS
desde archive.ubuntu.com (shim, GRUB y kernel HWE con sus módulos),
verifica cada `.deb` por SHA-256 contra el índice oficial, comprueba
que shim/GRUB/MokManager/kernel traen firma Authenticode y reconstruye
`efi.img`, initramfs y modloop con esa cadena (requiere python3,
depmod, mtools, squashfs-tools y cpio). `--test-qemu-secureboot`
arranca la ISO en QEMU/OVMF con Secure Boot y claves Microsoft y exige
login serial con «Secure boot enabled» en el log del kernel.
