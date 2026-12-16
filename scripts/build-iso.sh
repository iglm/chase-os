#!/bin/sh
# build-iso.sh - Construye la ISO booteable de ChaseOS (live, x86_64).
# Build the bootable ChaseOS ISO (live, x86_64).
#
# Autor / Author: Lucas Mateo Tabares Franco - Licencia MIT / MIT License
#
# Ediciones / Editions:
#   desktop  (defecto) escritorio liviano Xorg+Openbox+tint2, Chase
#            visible en navegador (chase desktop) y terminal; el menu de
#            arranque tambien ofrece "solo terminal".
#   terminal solo consola Chase, ISO mas pequena, para PCs viejos.
#
# Que hace / What it does:
#   1. Descarga la ISO oficial Alpine "standard" fijada por version y
#      verifica su SHA-256.
#   2. Descarga chaseusb.apkovl.tar.gz de la release fijada de Chase y
#      verifica su SHA-256; de ahi toma el binario `chase` verificado.
#   3. Reconstruye el apkovl desde rootfs/ de este repo (incluye
#      chase-install). En la edicion desktop suma los paquetes Alpine
#      fijados en desktop-packages.txt (verificados por SHA-256) y la
#      capa rootfs-desktop/ (sesion Openbox). Alpine diskless encuentra
#      el apkovl solo y arranca sin tocar el disco interno.
#   4. Reconstruye una ISO hibrida BIOS+UEFI (syslinux + El Torito EFI +
#      GPT basdat, espejo de la ISO oficial Alpine) para USB con
#      Rufus/balenaEtcher/dd/Ventoy.
#
# Uso / Usage:
#   scripts/build-iso.sh [--edition desktop|terminal] [directorio-salida]
#   scripts/build-iso.sh --test-qemu <iso>
#
# Variables: CHASE_VERSION, APKOVL_SHA256 (obligatorio si cambias la
# version), CHASEOS_ROOTFS, CHASEOS_ROOTFS_DESKTOP, DESKTOP_PACKAGES,
# WORK_DIR, KEEP_WORK=1.
# Requisitos: xorriso, curl o wget, tar, gzip, sha256sum.
set -eu

CHASE_VERSION=${CHASE_VERSION:-0.21.16}
ALPINE_VERSION=3.25.1
ALPINE_BRANCH=v${ALPINE_VERSION%.*}
ALPINE_ISO="alpine-standard-${ALPINE_VERSION}-x86_64.iso"
ALPINE_URL="https://dl-cdn.alpinelinux.org/alpine/${ALPINE_BRANCH}/releases/x86_64/${ALPINE_ISO}"
ALPINE_SHA256=13057c3b790989a1a37a7543818545152a78d6eb7e90c8cbe7b48e98fc19fbc9
APKOVL_URL="https://github.com/iglm/chase/releases/download/v${CHASE_VERSION}/chaseusb.apkovl.tar.gz"
APKOVL_SHA256=${APKOVL_SHA256:-792e178b5d2ca73cc4dd1c89bf00fce3d2c79cff6aba352fed6c25e6429bb40a}
CMDLINE_BASE="modules=loop,squashfs,sd-mod,usb-storage console=ttyS0,115200 console=tty0"

die() { echo "ERROR: $*" >&2; exit 1; }
log() { echo "==> $*"; }
need_cmd() { command -v "$1" >/dev/null 2>&1 || die "falta el comando requerido: $1"; }

download() {
  if command -v curl >/dev/null 2>&1; then curl -fL --retry 3 -o "$2" "$1"
  elif command -v wget >/dev/null 2>&1; then wget -O "$2" "$1"
  else die "se necesita curl o wget para descargar"; fi
}

verify_sha256() {
  actual=$(sha256sum "$1" | awk '{print $1}')
  [ "$actual" = "$2" ] || die "SHA-256 no coincide para $1: esperado $2, obtenido $actual"
}

# ---------------------------------------------------------------- QEMU test
test_qemu() {
  iso=$1
  [ -f "$iso" ] || die "no existe la ISO: $iso"
  need_cmd qemu-system-x86_64
  out=${TEST_OUT:-./qemu-test}
  mkdir -p "$out"
  code=${OVMF_CODE:-/usr/share/OVMF/OVMF_CODE_4M.fd}
  vars_src=${OVMF_VARS:-/usr/share/OVMF/OVMF_VARS_4M.fd}
  [ -f "$code" ] && [ -f "$vars_src" ] || die "OVMF no encontrado; define OVMF_CODE y OVMF_VARS"
  for mode in uefi bios; do
    log "QEMU $mode: arrancando $iso (sin disco interno)"
    cp "$vars_src" "$out/OVMF_VARS-$mode.fd"
    if [ "$mode" = uefi ]; then
      set -- -drive "if=pflash,format=raw,readonly=on,file=$code" \
             -drive "if=pflash,format=raw,file=$out/OVMF_VARS-$mode.fd"
    else set --; fi
    qemu-system-x86_64 -m 2048 -smp 2 "$@" \
      -cdrom "$iso" -boot order=d -nic user,model=e1000e \
      -display none -serial "file:$out/serial-$mode.log" \
      -monitor "unix:$out/monitor-$mode.sock,server,nowait" \
      -pidfile "$out/qemu-$mode.pid" -daemonize
    pid=$(cat "$out/qemu-$mode.pid"); waited=0
    while [ "$waited" -lt 300 ]; do
      grep -q "login:" "$out/serial-$mode.log" 2>/dev/null && break
      kill -0 "$pid" 2>/dev/null || die "QEMU $mode murio; ver $out/serial-$mode.log"
      sleep 5; waited=$((waited + 5))
    done
    grep -q "login:" "$out/serial-$mode.log" \
      || { kill "$pid" 2>/dev/null || true; die "QEMU $mode: sin login en 300 s"; }
    if command -v socat >/dev/null 2>&1; then
      echo "screendump $out/screen-$mode.ppm" | socat - "UNIX-CONNECT:$out/monitor-$mode.sock" >/dev/null 2>&1 || true
      sleep 2
    fi
    kill "$pid" 2>/dev/null || true
    log "QEMU $mode OK: login serial en ~${waited}s; captura en $out/screen-$mode.ppm"
  done
}

if [ "${1:-}" = "--test-qemu" ]; then
  [ $# -eq 2 ] || die "uso: $0 --test-qemu <iso>"
  test_qemu "$2"; exit 0
fi

EDITION=desktop
if [ "${1:-}" = "--edition" ]; then
  [ $# -ge 2 ] || die "uso: $0 --edition desktop|terminal [salida]"
  EDITION=$2; shift 2
fi
case "$EDITION" in desktop|terminal) ;; *) die "edicion desconocida: $EDITION" ;; esac
if [ "$EDITION" = desktop ]; then ISO_NAME="chaseos-${CHASE_VERSION}-x86_64.iso"
else ISO_NAME="chaseos-${CHASE_VERSION}-terminal-x86_64.iso"; fi

need_cmd xorriso; need_cmd tar; need_cmd gzip; need_cmd sha256sum; need_cmd awk
OUT_DIR=${1:-.}; mkdir -p "$OUT_DIR"; OUT_DIR=$(CDPATH= cd -- "$OUT_DIR" && pwd)
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

find_dir() { # env-valor candidatos...
  if [ -n "$1" ]; then echo "$1"; return; fi
  shift
  for cand in "$@"; do [ -d "$cand" ] && { echo "$cand"; return; }; done
}
ROOTFS=$(find_dir "${CHASEOS_ROOTFS:-}" "$SCRIPT_DIR/../rootfs" "$SCRIPT_DIR/rootfs" ./rootfs)
[ -n "$ROOTFS" ] && [ -f "$ROOTFS/usr/local/bin/chase-install" ] \
  || die "no encontre rootfs/ de chase-os con chase-install; define CHASEOS_ROOTFS"
ROOTFS=$(CDPATH= cd -- "$ROOTFS" && pwd)

WORK_DIR=${WORK_DIR:-$(mktemp -d)}
mkdir -p "$WORK_DIR/dl" "$WORK_DIR/tree" "$WORK_DIR/overlay" "$WORK_DIR/apkovl-src" "$WORK_DIR/pkgs"
if [ "${KEEP_WORK:-}" != 1 ]; then trap 'rm -rf "$WORK_DIR"' EXIT INT TERM; fi
log "ChaseOS $EDITION: Chase v$CHASE_VERSION + Alpine $ALPINE_VERSION -> $OUT_DIR/$ISO_NAME"

[ -f "$WORK_DIR/dl/$ALPINE_ISO" ] || download "$ALPINE_URL" "$WORK_DIR/dl/$ALPINE_ISO"
verify_sha256 "$WORK_DIR/dl/$ALPINE_ISO" "$ALPINE_SHA256"; log "SHA-256 OK: Alpine ISO"
[ -f "$WORK_DIR/dl/chaseusb.apkovl.tar.gz" ] || download "$APKOVL_URL" "$WORK_DIR/dl/chaseusb.apkovl.tar.gz"
verify_sha256 "$WORK_DIR/dl/chaseusb.apkovl.tar.gz" "$APKOVL_SHA256"; log "SHA-256 OK: apkovl Chase"

log "Extrayendo arbol Alpine"
rm -rf "$WORK_DIR/tree"; mkdir -p "$WORK_DIR/tree"
xorriso -osirrox on -indev "$WORK_DIR/dl/$ALPINE_ISO" -extract / "$WORK_DIR/tree" >/dev/null 2>&1
chmod -R u+w "$WORK_DIR/tree"
tar -xzf "$WORK_DIR/dl/chaseusb.apkovl.tar.gz" -C "$WORK_DIR/apkovl-src"
[ -f "$WORK_DIR/apkovl-src/usr/local/bin/chase" ] || die "el apkovl verificado no trae usr/local/bin/chase"

rm -rf "$WORK_DIR/overlay"; mkdir -p "$WORK_DIR/overlay"
cp -a "$ROOTFS/." "$WORK_DIR/overlay/"
mkdir -p "$WORK_DIR/overlay/usr/local/bin" "$WORK_DIR/overlay/usr/local/share/chase"
install -m 0755 "$WORK_DIR/apkovl-src/usr/local/bin/chase" "$WORK_DIR/overlay/usr/local/bin/chase"
[ -f "$WORK_DIR/apkovl-src/usr/local/share/chase/ca-certificates.crt" ] && \
  install -m 0644 "$WORK_DIR/apkovl-src/usr/local/share/chase/ca-certificates.crt" \
    "$WORK_DIR/overlay/usr/local/share/chase/ca-certificates.crt"

# Servicios de arranque que el initramfs de Alpine NO agrega cuando hay
# apkovl (solo los agrega sin apkovl o con /etc/.default_boot_services,
# que ademas activaria firstboot). Sin modloop/hwdrivers no hay drivers
# (red, GPU, input): se declaran explicitos, sin firstboot.
add_service() { # runlevel servicio
  mkdir -p "$WORK_DIR/overlay/etc/runlevels/$1"
  ln -sf "/etc/init.d/$2" "$WORK_DIR/overlay/etc/runlevels/$1/$2"
}
for s in devfs dmesg hwdrivers modloop; do add_service sysinit "$s"; done
for s in modules sysctl hostname bootmisc syslog; do add_service boot "$s"; done
for s in mount-ro killprocs savecache; do add_service shutdown "$s"; done
if [ "$EDITION" = desktop ]; then
  for s in udev udev-trigger udev-settle; do add_service sysinit "$s"; done
  add_service default dbus
else
  add_service sysinit mdev
fi

# Live desde ISO/USB de solo lectura sin persistencia: sesion en RAM,
# nunca toca el disco interno (ver chase-usb-init upstream si ya lo trae).
INIT="$WORK_DIR/overlay/usr/local/bin/chase-usb-init"
if ! grep -q CHASE_LIVE_RAM_FALLBACK "$INIT"; then
  awk '
    !done && $0 == "  return 1" {
      print "  # CHASE_LIVE_RAM_FALLBACK: live desde ISO/USB de solo lectura sin"
      print "  # persistencia CHASEDATA: sesion temporal en RAM, se pierde al"
      print "  # apagar y nunca toca el disco interno."
      print "  mkdir -p /run/chasedata-live"
      print "  echo \"ChaseOS live: sin persistencia CHASEDATA; sesion temporal en RAM.\" >&2"
      print "  printf \"%s\\n\" /run/chasedata-live"
      print "  return 0"
      done = 1
    }
    { print }
    END { if (!done) exit 1 }
  ' "$INIT" > "$INIT.new" || die "no pude parchear chase-usb-init"
  mv "$INIT.new" "$INIT"
fi
grep -q '^ttyS0::' "$WORK_DIR/overlay/etc/inittab" || \
  printf 'ttyS0::respawn:/sbin/getty -L 115200 ttyS0 vt100\n' >> "$WORK_DIR/overlay/etc/inittab"

if [ "$EDITION" = desktop ]; then
  PKG_LIST=${DESKTOP_PACKAGES:-$SCRIPT_DIR/desktop-packages.txt}
  [ -f "$PKG_LIST" ] || die "falta la lista fijada de paquetes: $PKG_LIST"
  ROOTFS_DESKTOP=$(find_dir "${CHASEOS_ROOTFS_DESKTOP:-}" \
    "$SCRIPT_DIR/../rootfs-desktop" "$SCRIPT_DIR/rootfs-desktop" ./rootfs-desktop)
  [ -n "$ROOTFS_DESKTOP" ] && [ -d "$ROOTFS_DESKTOP" ] \
    || die "no encontre rootfs-desktop/; define CHASEOS_ROOTFS_DESKTOP"
  log "Escritorio liviano: descargando/verificando paquetes Alpine fijados"
  count=0
  while read -r repo file hash; do
    case "$repo" in ''|'#'*) continue ;; esac
    if [ ! -f "$WORK_DIR/pkgs/$file" ]; then
      download "https://dl-cdn.alpinelinux.org/alpine/${ALPINE_BRANCH}/$repo/x86_64/$file" \
        "$WORK_DIR/pkgs/$file"
    fi
    verify_sha256 "$WORK_DIR/pkgs/$file" "$hash"
    # .apk = tar.gz con metadatos .SIGN/.PKGINFO y scripts de instalacion;
    # en el overlay solo va el contenido (sin scripts: la sesion no los
    # necesita y asi el arranque live es determinista).
    tar -xzf "$WORK_DIR/pkgs/$file" -C "$WORK_DIR/overlay" \
      --exclude='.SIGN.*' --exclude='.PKGINFO' --exclude='.pre-*' \
      --exclude='.post-*' --exclude='.trigger' 2>/dev/null \
      || die "no pude desempaquetar $file"
    count=$((count + 1))
  done < "$PKG_LIST"
  log "Paquetes de escritorio integrados: $count"
  cp -a "$ROOTFS_DESKTOP/." "$WORK_DIR/overlay/"
  # Xorg sin GL (mesa/llvm excluidos a proposito): modesetting con
  # aceleracion desactivada; fbdev/vesa quedan como respaldo.
  mkdir -p "$WORK_DIR/overlay/etc/X11/xorg.conf.d"
  cat > "$WORK_DIR/overlay/etc/X11/xorg.conf.d/20-chaseos.conf" <<'EOF'
Section "Device"
    Identifier "ChaseOS GPU"
    Driver "modesetting"
    Option "AccelMethod" "none"
EndSection
Section "InputClass"
    Identifier "ChaseOS libinput"
    MatchIsKeyboard "on"
    Driver "libinput"
    Option "XkbLayout" "latam"
EndSection
Section "InputClass"
    Identifier "ChaseOS libinput pointer"
    MatchIsPointer "on"
    Driver "libinput"
EndSection
EOF
  # tty1: sesion live (escritorio por defecto, terminal por menu).
  sed -i 's|^tty1::respawn:.*|tty1::respawn:/usr/local/bin/chase-live-session|' \
    "$WORK_DIR/overlay/etc/inittab"
  grep -q chase-live-session "$WORK_DIR/overlay/etc/inittab" \
    || die "no pude apuntar tty1 a chase-live-session"
fi
chmod 0755 "$WORK_DIR/overlay/usr/local/bin/"* "$WORK_DIR/overlay/etc/local.d/chase-usb.start"

log "Empaquetando chaseusb.apkovl.tar.gz (determinista)"
if tar --version >/dev/null 2>&1; then
  (cd "$WORK_DIR/overlay" && tar --sort=name --owner=0 --group=0 --numeric-owner -cf - .) \
    | gzip -n > "$WORK_DIR/tree/chaseusb.apkovl.tar.gz"
else
  (cd "$WORK_DIR/overlay" && tar -cf - .) | gzip -n > "$WORK_DIR/tree/chaseusb.apkovl.tar.gz"
fi

# Menu de arranque: escritorio (defecto) y solo terminal.
if [ "$EDITION" = desktop ]; then
  cat > "$WORK_DIR/tree/boot/grub/grub.cfg" <<EOF
set timeout=5
set default=0

menuentry "ChaseOS live - escritorio liviano" {
linux	/boot/vmlinuz-lts $CMDLINE_BASE chaseos.mode=desktop
initrd	/boot/initramfs-lts
}
menuentry "ChaseOS live - solo terminal" {
linux	/boot/vmlinuz-lts $CMDLINE_BASE chaseos.mode=terminal
initrd	/boot/initramfs-lts
}
EOF
  cat > "$WORK_DIR/tree/boot/syslinux/syslinux.cfg" <<EOF
TIMEOUT 50
PROMPT 1
DEFAULT chaseos-desktop

LABEL chaseos-desktop
MENU LABEL ChaseOS live - escritorio liviano
KERNEL /boot/vmlinuz-lts
INITRD /boot/initramfs-lts
FDTDIR /boot/dtbs-lts
APPEND $CMDLINE_BASE chaseos.mode=desktop

LABEL chaseos-terminal
MENU LABEL ChaseOS live - solo terminal
KERNEL /boot/vmlinuz-lts
INITRD /boot/initramfs-lts
FDTDIR /boot/dtbs-lts
APPEND $CMDLINE_BASE chaseos.mode=terminal
EOF
else
  cat > "$WORK_DIR/tree/boot/grub/grub.cfg" <<EOF
set timeout=3

menuentry "ChaseOS live - solo terminal (probar sin instalar)" {
linux	/boot/vmlinuz-lts $CMDLINE_BASE chaseos.mode=terminal
initrd	/boot/initramfs-lts
}
EOF
  cat > "$WORK_DIR/tree/boot/syslinux/syslinux.cfg" <<EOF
TIMEOUT 30
PROMPT 1
DEFAULT chaseos

LABEL chaseos
MENU LABEL ChaseOS live - solo terminal (probar sin instalar)
KERNEL /boot/vmlinuz-lts
INITRD /boot/initramfs-lts
FDTDIR /boot/dtbs-lts
APPEND $CMDLINE_BASE chaseos.mode=terminal
EOF
fi
cat > "$WORK_DIR/tree/README-CHASEOS.txt" <<EOF
ChaseOS live $CHASE_VERSION ($EDITION, x86_64)
Autor: Lucas Mateo Tabares Franco - Licencia MIT
Base: Alpine Linux $ALPINE_VERSION diskless (ISO oficial; se agrego la
capa chaseusb.apkovl.tar.gz y el menu de arranque).

Arranca en modo live: sistema en RAM, disco interno intacto. Para
instalar (junto a Windows o todo el disco) ejecuta: chase-install
Persistencia en particion CHASEDATA o carpeta ChaseUSB/; sin ella la
sesion es temporal en RAM.

Licencias: ChaseOS MIT. Alpine y sus paquetes conservan sus licencias
(kernel Linux y BusyBox GPL-2.0, musl MIT, Xorg/Openbox y demas por
paquete); codigo fuente en https://alpinelinux.org. Distribuir esta
ISO exige cumplir esas licencias (avisos y oferta de fuente).
EOF

log "Reconstruyendo ISO hibrida BIOS+UEFI con xorriso"
xorriso -as mkisofs \
  -o "$OUT_DIR/$ISO_NAME" \
  -V "CHASEOS $CHASE_VERSION x86_64" \
  --modification-date='2026121600000000' \
  -isohybrid-mbr "$WORK_DIR/tree/boot/syslinux/isohdpfx.bin" \
  -partition_cyl_align on -partition_offset 0 \
  -partition_hd_cyl 64 -partition_sec_hd 32 \
  --mbr-force-bootable -iso_mbr_part_type 0x00 \
  -c /boot/syslinux/boot.cat \
  -b /boot/syslinux/isolinux.bin \
  -no-emul-boot -boot-load-size 4 -boot-info-table \
  -eltorito-alt-boot \
  -e /boot/grub/efi.img \
  -no-emul-boot -boot-load-size 2880 \
  -isohybrid-gpt-basdat \
  -r -J "$WORK_DIR/tree" >/dev/null 2>&1 \
  || die "xorriso fallo reconstruyendo la ISO"

size=$(wc -c < "$OUT_DIR/$ISO_NAME" | tr -d ' ')
hash=$(sha256sum "$OUT_DIR/$ISO_NAME" | awk '{print $1}')
printf '%s  %s\n' "$hash" "$ISO_NAME" > "$OUT_DIR/$ISO_NAME.sha256"
log "ISO lista: $OUT_DIR/$ISO_NAME"
log "Edicion: $EDITION | Tamano: $size bytes | SHA-256: $hash"
