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
# Secure Boot (--secure-boot, combinable con --edition): Alpine no
# publica shim/GRUB/kernel firmados, asi que esta variante usa la
# cadena firmada estandar de Ubuntu 24.04 LTS (archive.ubuntu.com,
# paquetes verificados por SHA-256 contra el indice oficial):
# shim firmado por Microsoft UEFI CA -> GRUB firmado por Canonical ->
# kernel Ubuntu firmado por Canonical (modulos firmados en el
# modloop). El userspace sigue siendo Alpine diskless + Chase; solo
# cambian kernel/modulos/initramfs y el cargador EFI. Sin esto, un PC
# con Secure Boot activado rechaza la ISO ("Secure Boot Violation").
# Requisitos extra: python3, depmod (kmod), mtools, squashfs-tools,
# cpio. La instalacion a disco todavia NO instala esta cadena firmada.
#
# Que hace / What it does:
#   1. Descarga la ISO oficial Alpine "standard" fijada por version y
#      verifica su SHA-256.
#   2. Descarga chase-linux-amd64.tar.gz + SHA256SUMS.txt de la release
#      fijada de Chase y verifica el SHA-256 contra ese manifiesto
#      oficial antes de usar el binario `chase`. (La release 0.22.8 ya
#      no publica chaseusb.apkovl.tar.gz; el apkovl se reconstruye aqui
#      desde rootfs/ de este repo.)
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
#   scripts/build-iso.sh [--edition desktop|terminal] [--secure-boot] [salida]
#   scripts/build-iso.sh --test-qemu <iso>
#   scripts/build-iso.sh --test-qemu-secureboot <iso>
#   scripts/build-iso.sh --verificar-manifiesto   (solo lectura)
#
# Variables: CHASE_VERSION (defecto: la fijada en ../manifiesto.env,
# sincronizada con buildinfo de Chase; manifiesto con fecha y
# caducidad: vencido o con ISO publicada distinta = aviso OBSOLETO),
# CHASE_TARBALL_SHA256 (fija el hash esperado; si no, se verifica
# contra SHA256SUMS.txt de la misma release), CHASE_BIN_LOCAL (binario
# local ya verificado por ti, exige CHASE_BIN_SHA256), CHASEOS_ROOTFS,
# WORK_DIR, KEEP_WORK=1.
# Requisitos: xorriso, curl o wget, tar, gzip, sha256sum y Go
# (compila tools/chaseos-diag, diagnostico propio en Go con
# goroutines; sin Go se declara y no se construye a medias).
set -eu

# Manifiesto de versiones (../manifiesto.env): fuente unica con fecha
# y caducidad. Se parsea clave=valor, nunca se ejecuta como shell.
SCRIPT_DIR_EARLY=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
MANIFIESTO_FILE=${CHASEOS_MANIFIESTO:-$SCRIPT_DIR_EARLY/../manifiesto.env}
manifiesto_get() { # clave
  [ -f "$MANIFIESTO_FILE" ] || return 0
  awk -F= -v k="$1" '$1 == k {sub(/^[^=]*=/, ""); gsub(/[ \r]/, ""); print; exit}' "$MANIFIESTO_FILE"
}
MANIFIESTO_CHASE=$(manifiesto_get CHASE_VERSION)
MANIFIESTO_ALPINE=$(manifiesto_get ALPINE_VERSION)
ISO_PUBLICADA=$(manifiesto_get ISO_PUBLICADA_CHASE_VERSION)
MANIFIESTO_FECHA=$(manifiesto_get MANIFIESTO_FECHA)
MANIFIESTO_CADUCA=$(manifiesto_get MANIFIESTO_CADUCA)
RUSTYARD_VERSION=$(manifiesto_get RUSTYARD_VERSION)
RUSTYARD_CLI_SHA256=$(manifiesto_get RUSTYARD_CLI_SHA256)
# Chase fijado EXACTO para esta ISO: el del manifiesto, sincronizado
# con internal/buildinfo de Chase. La ISO
# precarga solo el tarball oficial de esa release verificado contra
# SHA256SUMS.txt; nunca un build local sin hash declarado ni otra
# version en silencio. Sin manifiesto no se adivina la version.
[ -n "$MANIFIESTO_CHASE" ] || { echo "ERROR: falta CHASE_VERSION en $MANIFIESTO_FILE; no construyo adivinando la version de Chase." >&2; exit 1; }
CHASE_VERSION=${CHASE_VERSION:-$MANIFIESTO_CHASE}
ALPINE_VERSION=${MANIFIESTO_ALPINE:-3.25.1}
ALPINE_BRANCH=v${ALPINE_VERSION%.*}
ALPINE_ISO="alpine-standard-${ALPINE_VERSION}-x86_64.iso"
ALPINE_URL="https://dl-cdn.alpinelinux.org/alpine/${ALPINE_BRANCH}/releases/x86_64/${ALPINE_ISO}"
ALPINE_SHA256=13057c3b790989a1a37a7543818545152a78d6eb7e90c8cbe7b48e98fc19fbc9
CHASE_TARBALL="chase-linux-amd64.tar.gz"
CHASE_RELEASE_URL="https://github.com/iglm/chase/releases/download/v${CHASE_VERSION}"
CMDLINE_BASE="modules=loop,squashfs,sd-mod,usb-storage console=ttyS0,115200 console=tty0"

die() { echo "ERROR: $*" >&2; exit 1; }
log() { echo "==> $*"; }
need_cmd() { command -v "$1" >/dev/null 2>&1 || die "falta el comando requerido: $1"; }

download() {
  # Solo https y escritura atomica: un corte de red o de luz nunca
  # deja un archivo a medias que luego parezca valido.
  case "$1" in https://*) ;; *) die "descarga rechazada, no es https: $1" ;; esac
  part="$2.part.$$"
  rm -f "$part"
  if command -v curl >/dev/null 2>&1; then curl -fL --proto '=https' --retry 3 -o "$part" "$1"
  elif command -v wget >/dev/null 2>&1; then wget -O "$part" "$1"
  else die "se necesita curl o wget para descargar. Siguiente paso: instala curl y vuelve a correr el script."; fi \
    || { rm -f "$part"; die "no pude descargar $1. Revisa tu conexion y vuelve a correr el script; nada quedo a medias."; }
  mv "$part" "$2"
}

verify_sha256() {
  actual=$(sha256sum "$1" | awk '{print $1}')
  [ "$actual" = "$2" ] || die "SHA-256 no coincide para $1: esperado $2, obtenido $actual"
}

# Solo lectura: versiones, fecha y caducidad del manifiesto, con aviso
# OBSOLETO si vencio o si la ISO publicada no es la version fijada.
# Salida clave=valor exportable; exit 3 si hay obsolescencia.
verificar_manifiesto() {
  hoy=${CHASEOS_HOY:-$(date +%F)}
  estado=vigente; rc=0
  printf 'CHASE_VERSION=%s\nALPINE_VERSION=%s\nISO_PUBLICADA_CHASE_VERSION=%s\nMANIFIESTO_FECHA=%s\nMANIFIESTO_CADUCA=%s\nHOY=%s\n' \
    "$CHASE_VERSION" "$ALPINE_VERSION" "${ISO_PUBLICADA:-desconocida}" \
    "${MANIFIESTO_FECHA:-desconocida}" "${MANIFIESTO_CADUCA:-desconocida}" "$hoy"
  if [ -z "$MANIFIESTO_CADUCA" ] || [ "$hoy" \> "$MANIFIESTO_CADUCA" ]; then
    echo "AVISO OBSOLETO: el manifiesto vencio (caduca ${MANIFIESTO_CADUCA:-sin fecha}, hoy $hoy); re-verifica la version de Chase en su buildinfo antes de construir." >&2
    estado=obsoleto; rc=3
  fi
  if [ "$ISO_PUBLICADA" != "$CHASE_VERSION" ]; then
    echo "AVISO OBSOLETO: la ISO publicada trae Chase ${ISO_PUBLICADA:-desconocida} y el manifiesto fija $CHASE_VERSION; la descargable NO es la version actual hasta reconstruir y republicar la ISO." >&2
    estado=obsoleto; rc=3
  fi
  if [ "$CHASE_VERSION" != "$MANIFIESTO_CHASE" ]; then
    echo "AVISO: CHASE_VERSION=$CHASE_VERSION difiere del manifiesto ($MANIFIESTO_CHASE) por variable de entorno; queda declarado, no en silencio." >&2
  fi
  printf 'MANIFIESTO_ESTADO=%s\n' "$estado"
  return $rc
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
    sleep 25
    if grep -q "Reiniciando en 5 segundos" "$out/serial-$mode.log" 2>/dev/null; then
      kill "$pid" 2>/dev/null || true; die "QEMU $mode: bucle de reinicio Chase detectado en serial"
    fi
    if command -v socat >/dev/null 2>&1; then
      echo "screendump $out/screen-$mode.ppm" | socat - "UNIX-CONNECT:$out/monitor-$mode.sock" >/dev/null 2>&1 || true
      sleep 2
    fi
    kill "$pid" 2>/dev/null || true
    log "QEMU $mode OK: login serial en ~${waited}s; captura en $out/screen-$mode.ppm"
  done
}


# QEMU con Secure Boot REAL: OVMF secboot + variables con claves
# Microsoft (db). La ISO sin firmar debe fallar aqui (Access Denied);
# la variante --secure-boot debe llegar a login: con "Secure boot
# enabled" en el log serial del kernel.
test_qemu_secureboot() {
  iso=$1
  [ -f "$iso" ] || die "no existe la ISO: $iso"
  need_cmd qemu-system-x86_64
  out=${TEST_OUT:-./qemu-test-secureboot}
  mkdir -p "$out"
  code=${OVMF_CODE_SB:-/usr/share/OVMF/OVMF_CODE_4M.secboot.fd}
  vars_src=${OVMF_VARS_MS:-/usr/share/OVMF/OVMF_VARS_4M.ms.fd}
  [ -f "$code" ] && [ -f "$vars_src" ] || die "OVMF Secure Boot no encontrado; define OVMF_CODE_SB y OVMF_VARS_MS"
  cp "$vars_src" "$out/OVMF_VARS-ms.fd"
  log "QEMU Secure Boot: arrancando $iso (sin disco interno)"
  qemu-system-x86_64 -machine q35,smm=on \
    -global driver=cfi.pflash01,property=secure,value=on \
    -m 2048 -smp 2 \
    -drive "if=pflash,format=raw,readonly=on,file=$code" \
    -drive "if=pflash,format=raw,file=$out/OVMF_VARS-ms.fd" \
    -cdrom "$iso" -boot order=d -nic user,model=e1000e \
    -display none -serial "file:$out/serial-secureboot.log" \
    -monitor "unix:$out/monitor-secureboot.sock,server,nowait" \
    -pidfile "$out/qemu-secureboot.pid" -daemonize
  pid=$(cat "$out/qemu-secureboot.pid"); waited=0
  while [ "$waited" -lt 300 ]; do
    grep -q "login:" "$out/serial-secureboot.log" 2>/dev/null && break
    kill -0 "$pid" 2>/dev/null || die "QEMU Secure Boot murio; ver $out/serial-secureboot.log"
    sleep 5; waited=$((waited + 5))
  done
  if command -v socat >/dev/null 2>&1; then
    echo "screendump $out/screen-secureboot.ppm" | socat - "UNIX-CONNECT:$out/monitor-secureboot.sock" >/dev/null 2>&1 || true
    sleep 2
  fi
  kill "$pid" 2>/dev/null || true
  grep -q "login:" "$out/serial-secureboot.log" \
    || die "QEMU Secure Boot: sin login en 300 s (ver $out/serial-secureboot.log)"
  grep -qi "secure boot enabled" "$out/serial-secureboot.log" \
    || die "QEMU: hubo login pero el kernel no reporta Secure Boot activado"
  log "QEMU Secure Boot OK: login serial en ~${waited}s con Secure Boot activado"
}

if [ "${1:-}" = "--verificar-manifiesto" ]; then
  verificar_manifiesto; exit $?
fi
if [ "${1:-}" = "--test-qemu" ]; then
  [ $# -eq 2 ] || die "uso: $0 --test-qemu <iso>"
  test_qemu "$2"; exit 0
fi
if [ "${1:-}" = "--test-qemu-secureboot" ]; then
  [ $# -eq 2 ] || die "uso: $0 --test-qemu-secureboot <iso>"
  test_qemu_secureboot "$2"; exit 0
fi

EDITION=desktop
SECURE_BOOT=0
while [ $# -gt 0 ]; do
  case "$1" in
    --edition) [ $# -ge 2 ] || die "uso: $0 --edition desktop|terminal [--secure-boot] [salida]"
               EDITION=$2; shift 2 ;;
    --secure-boot) SECURE_BOOT=1; shift ;;
    *) break ;;
  esac
done
case "$EDITION" in desktop|terminal) ;; *) die "edicion desconocida: $EDITION" ;; esac
SB_SUFFIX=""
[ "$SECURE_BOOT" = 1 ] && SB_SUFFIX="-secureboot"
if [ "$EDITION" = desktop ]; then ISO_NAME="chaseos-${CHASE_VERSION}${SB_SUFFIX}-x86_64.iso"
else ISO_NAME="chaseos-${CHASE_VERSION}-terminal${SB_SUFFIX}-x86_64.iso"; fi
EFI_LOAD_SIZE=2880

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
# Diagnostico propio en Go (tools/chaseos-diag): se compila aqui,
# estatico, y viaja en ambas ediciones. Sin Go no hay ISO a medias.
DIAG_SRC=$(find_dir "${CHASEOS_DIAG_SRC:-}" "$SCRIPT_DIR/../tools/chaseos-diag" ./tools/chaseos-diag)
if [ -n "${CHASEOS_DIAG_BIN:-}" ]; then
  [ -f "$CHASEOS_DIAG_BIN" ] || die "no existe CHASEOS_DIAG_BIN: $CHASEOS_DIAG_BIN"
elif [ -n "$DIAG_SRC" ] && [ -f "$DIAG_SRC/go.mod" ]; then
  need_cmd go
else
  die "no encontre tools/chaseos-diag; define CHASEOS_DIAG_SRC o CHASEOS_DIAG_BIN"
fi

WORK_DIR=${WORK_DIR:-$(mktemp -d)}
mkdir -p "$WORK_DIR/dl" "$WORK_DIR/tree" "$WORK_DIR/overlay" "$WORK_DIR/apkovl-src" "$WORK_DIR/pkgs"
if [ "${KEEP_WORK:-}" != 1 ]; then trap 'rm -rf "$WORK_DIR"' EXIT INT TERM; fi
verificar_manifiesto || true
log "ChaseOS $EDITION: Chase v$CHASE_VERSION + Alpine $ALPINE_VERSION -> $OUT_DIR/$ISO_NAME"

[ -f "$WORK_DIR/dl/$ALPINE_ISO" ] || download "$ALPINE_URL" "$WORK_DIR/dl/$ALPINE_ISO"
verify_sha256 "$WORK_DIR/dl/$ALPINE_ISO" "$ALPINE_SHA256"; log "SHA-256 OK: Alpine ISO"
if [ -n "${CHASE_BIN_LOCAL:-}" ]; then
  [ -n "${CHASE_BIN_SHA256:-}" ] || die "CHASE_BIN_LOCAL exige CHASE_BIN_SHA256: ningun binario entra a la ISO sin hash declarado"
  [ -f "$CHASE_BIN_LOCAL" ] || die "no existe CHASE_BIN_LOCAL: $CHASE_BIN_LOCAL"
  verify_sha256 "$CHASE_BIN_LOCAL" "$CHASE_BIN_SHA256"; log "SHA-256 OK: binario local declarado"
  mkdir -p "$WORK_DIR/apkovl-src/usr/local/bin"
  install -m 0755 "$CHASE_BIN_LOCAL" "$WORK_DIR/apkovl-src/usr/local/bin/chase"
else
  [ -f "$WORK_DIR/dl/SHA256SUMS.txt" ] || download "$CHASE_RELEASE_URL/SHA256SUMS.txt" "$WORK_DIR/dl/SHA256SUMS.txt"
  expected=${CHASE_TARBALL_SHA256:-$(awk -v f="$CHASE_TARBALL" '$2 == f || $2 == "*" f {print $1}' "$WORK_DIR/dl/SHA256SUMS.txt")}
  [ -n "$expected" ] || die "SHA256SUMS.txt de la release v$CHASE_VERSION no trae $CHASE_TARBALL; no construyo sin verificacion"
  [ -f "$WORK_DIR/dl/$CHASE_TARBALL" ] || download "$CHASE_RELEASE_URL/$CHASE_TARBALL" "$WORK_DIR/dl/$CHASE_TARBALL"
  verify_sha256 "$WORK_DIR/dl/$CHASE_TARBALL" "$expected"; log "SHA-256 OK: Chase v$CHASE_VERSION ($CHASE_TARBALL)"
  mkdir -p "$WORK_DIR/chase-bin"
  tar -xzf "$WORK_DIR/dl/$CHASE_TARBALL" -C "$WORK_DIR/chase-bin"
  chase_bin=$(find "$WORK_DIR/chase-bin" -type f -name chase | head -n 1)
  [ -n "$chase_bin" ] || die "el tarball verificado de Chase no trae el binario chase"
  mkdir -p "$WORK_DIR/apkovl-src/usr/local/bin"
  install -m 0755 "$chase_bin" "$WORK_DIR/apkovl-src/usr/local/bin/chase"
fi

log "Extrayendo arbol Alpine"
rm -rf "$WORK_DIR/tree"; mkdir -p "$WORK_DIR/tree"
xorriso -osirrox on -indev "$WORK_DIR/dl/$ALPINE_ISO" -extract / "$WORK_DIR/tree" >/dev/null 2>&1
chmod -R u+w "$WORK_DIR/tree"
[ -f "$WORK_DIR/apkovl-src/usr/local/bin/chase" ] || die "no quedo binario chase verificado para la ISO"

rm -rf "$WORK_DIR/overlay"; mkdir -p "$WORK_DIR/overlay"
cp -a "$ROOTFS/." "$WORK_DIR/overlay/"
mkdir -p "$WORK_DIR/overlay/usr/local/bin" "$WORK_DIR/overlay/usr/local/share/chase" "$WORK_DIR/overlay/usr/local/share/chaseos"
install -m 0755 "$WORK_DIR/apkovl-src/usr/local/bin/chase" "$WORK_DIR/overlay/usr/local/bin/chase"
# El manifiesto viaja dentro de la ISO: la sesion live puede declarar
# que version trae, de cuando es y cuando caduca esa declaracion.
[ -f "$MANIFIESTO_FILE" ] && install -m 0644 "$MANIFIESTO_FILE" "$WORK_DIR/overlay/usr/local/share/chaseos/manifiesto.env"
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
for s in modules sysctl hostname bootmisc syslog chaseos-campo; do add_service boot "$s"; done
for s in mount-ro killprocs savecache; do add_service shutdown "$s"; done
# Red real en portatiles: dhcpcd pide direccion en cable y wifi
# (el wifi se asocia con chase-wifi; dhcpcd solo no inventa redes).
add_service default dhcpcd
add_service default local
if [ "$EDITION" = desktop ]; then
  for s in udev udev-trigger udev-settle; do add_service sysinit "$s"; done
  add_service default dbus
  add_service default bluetooth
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

# Paquetes Alpine fijados por version y SHA-256 (repo archivo hash).
# En el overlay solo va el contenido del .apk, sin metadatos ni scripts
# de instalacion: la sesion live es determinista.
instalar_paquetes() { # lista etiqueta
  [ -f "$1" ] || die "falta la lista fijada de paquetes: $1"
  log "$2: descargando/verificando paquetes Alpine fijados"
  count=0
  while read -r repo file hash; do
    case "$repo" in ''|'#'*) continue ;; esac
    mkdir -p "$WORK_DIR/pkgs"
    if [ ! -f "$WORK_DIR/pkgs/$file" ]; then
      download "https://dl-cdn.alpinelinux.org/alpine/${ALPINE_BRANCH}/$repo/x86_64/$file" \
        "$WORK_DIR/pkgs/$file"
    fi
    verify_sha256 "$WORK_DIR/pkgs/$file" "$hash"
    tar -xzf "$WORK_DIR/pkgs/$file" -C "$WORK_DIR/overlay" \
      --exclude='.SIGN.*' --exclude='.PKGINFO' --exclude='.pre-*' \
      --exclude='.post-*' --exclude='.trigger' 2>/dev/null \
      || die "no pude desempaquetar $file"
    count=$((count + 1))
  done < "$1"
  log "$2: paquetes integrados: $count"
}

# Base de ambas ediciones: cryptsetup para CHASEDATA cifrada con LUKS
# opcional (la frase la pide la consola al arrancar; nada se formatea
# ni se cifra solo).
instalar_paquetes "${BASE_PACKAGES:-$SCRIPT_DIR/base-packages.txt}" "Base LUKS opcional"
# Paquetes extra de campo (wifi/firmware, rescate, red, editor,
# alternativas Rust): fijados igual, repo archivo sha256.
if [ -f "$SCRIPT_DIR/base-extra-packages.txt" ]; then
  instalar_paquetes "$SCRIPT_DIR/base-extra-packages.txt" "Base de campo"
fi
# Poda de firmware que no es wifi de portatil (unos 62 MB): routers,
# sensores y embebidos fuera; iwlwifi completo se queda porque el
# kernel pide un rango de API por dispositivo.
for poda in \
  lib/firmware/mediatek/mt7996 \
  lib/firmware/intel/vsc lib/firmware/intel/ish \
  lib/firmware/intel/vpu lib/firmware/intel/avs \
  lib/firmware/intel/qat \
  lib/firmware/ath11k/IPQ8074 lib/firmware/ath11k/IPQ6018 \
  lib/firmware/ath11k/IPQ5018 lib/firmware/ath11k/QCN9074 \
  lib/firmware/ath10k/WCN3990 \
  lib/firmware/cypress \
  lib/firmware/dell lib/firmware/hp lib/firmware/lenovo; do
  rm -rf "$WORK_DIR/overlay/$poda"
done
rm -rf "$WORK_DIR/overlay"/lib/firmware/intel/ipu* 2>/dev/null || true

# chaseos-diag: herramienta propia en Go, goroutines con contexto
# y cota, binario estatico sin dependencias. Se compila de la
# fuente del repo; nunca se descarga un binario sin hash.
if [ -n "${CHASEOS_DIAG_BIN:-}" ]; then
  install -m 0755 "$CHASEOS_DIAG_BIN" "$WORK_DIR/overlay/usr/local/bin/chaseos-diag"
else
  log "Compilando chaseos-diag (Go, estatico)"
  (cd "$DIAG_SRC" && CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build -trimpath -ldflags='-s -w' -o "$WORK_DIR/chaseos-diag" .) \
    || die "no pude compilar chaseos-diag; revisa Go y tools/chaseos-diag"
  install -m 0755 "$WORK_DIR/chaseos-diag" "$WORK_DIR/overlay/usr/local/bin/chaseos-diag"
fi

# chaseos-toon: codificador TOON en Go (ahorro de tokens al pasar
# tablas al modelo), compilado de tools/chaseos-toon igual que diag.
TOON_SRC=$(find_dir "${CHASEOS_TOON_SRC:-}" "$SCRIPT_DIR/../tools/chaseos-toon" ./tools/chaseos-toon)
if [ -n "$TOON_SRC" ] && [ -f "$TOON_SRC/go.mod" ]; then
  log "Compilando chaseos-toon (Go, estatico)"
  (cd "$TOON_SRC" && CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build -trimpath -ldflags='-s -w' -o "$WORK_DIR/chaseos-toon" .) \
    || die "no pude compilar chaseos-toon; revisa Go y tools/chaseos-toon"
  install -m 0755 "$WORK_DIR/chaseos-toon" "$WORK_DIR/overlay/usr/local/bin/chaseos-toon"
else
  die "no encontre tools/chaseos-toon; define CHASEOS_TOON_SRC"
fi

# Rustyard CLI estatica (tienda/gestor de apps Rust, MIT): fijada
# por version y SHA-256 en manifiesto.env, verificada antes de
# entrar. Nada se instala solo al arrancar: buscar es libre,
# instalar pide confirmacion del dueno (rustyard install <app>).
if [ -n "$RUSTYARD_VERSION" ] && [ -n "$RUSTYARD_CLI_SHA256" ]; then
  RY_TARBALL="rustyard-cli-v${RUSTYARD_VERSION}-x86_64-unknown-linux-static.tar.gz"
  [ -f "$WORK_DIR/dl/$RY_TARBALL" ] || download \
    "https://github.com/rustyardorg/rustyard/releases/download/v${RUSTYARD_VERSION}/$RY_TARBALL" \
    "$WORK_DIR/dl/$RY_TARBALL"
  verify_sha256 "$WORK_DIR/dl/$RY_TARBALL" "$RUSTYARD_CLI_SHA256"
  log "SHA-256 OK: Rustyard CLI v$RUSTYARD_VERSION (estatica, Alpine incluida)"
  mkdir -p "$WORK_DIR/rustyard-bin"
  tar -xzf "$WORK_DIR/dl/$RY_TARBALL" -C "$WORK_DIR/rustyard-bin"
  ry_bin=$(find "$WORK_DIR/rustyard-bin" -type f -name rustyard | head -n 1)
  [ -n "$ry_bin" ] || die "el tarball verificado de Rustyard no trae el binario rustyard"
  install -m 0755 "$ry_bin" "$WORK_DIR/overlay/usr/local/bin/rustyard"
else
  log "AVISO: manifiesto sin RUSTYARD_VERSION/SHA256; la ISO va sin Rustyard, declarado"
fi

if [ "$EDITION" = desktop ]; then
  ROOTFS_DESKTOP=$(find_dir "${CHASEOS_ROOTFS_DESKTOP:-}" \
    "$SCRIPT_DIR/../rootfs-desktop" "$SCRIPT_DIR/rootfs-desktop" ./rootfs-desktop)
  [ -n "$ROOTFS_DESKTOP" ] && [ -d "$ROOTFS_DESKTOP" ] \
    || die "no encontre rootfs-desktop/; define CHASEOS_ROOTFS_DESKTOP"
  instalar_paquetes "${DESKTOP_PACKAGES:-$SCRIPT_DIR/desktop-packages.txt}" "Escritorio liviano"
  if [ -f "$SCRIPT_DIR/desktop-extra-packages.txt" ]; then
    instalar_paquetes "$SCRIPT_DIR/desktop-extra-packages.txt" "Escritorio de campo"
  fi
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
chmod 0755 "$WORK_DIR/overlay/usr/local/bin/"* "$WORK_DIR/overlay/etc/local.d/chase-usb.start" "$WORK_DIR/overlay/etc/network/if-up.d/chase-sync"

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
Manifiesto de versiones: fecha $MANIFIESTO_FECHA, caduca $MANIFIESTO_CADUCA
(/usr/local/share/chaseos/manifiesto.env dentro de la sesion live).
Base: Alpine Linux $ALPINE_VERSION diskless (ISO oficial; se agrego la
capa chaseusb.apkovl.tar.gz y el menu de arranque).

Arranca en modo live: sistema en RAM, disco interno intacto. Para
instalar (junto a Windows o todo el disco) ejecuta: chase-install
Persistencia en particion CHASEDATA o carpeta ChaseUSB/; sin ella la
sesion es temporal en RAM.

Herramientas de campo: chase-wifi (wifi, clave solo en RAM),
chaseos-diag (diagnostico en espanol, exportable a la USB),
chase-bienvenida (que probar y en que orden) y rustyard (buscar
apps Rust; instalar solo con tu confirmacion, nunca solo).
Licencias: ChaseOS, chaseos-diag y chaseos-toon MIT; Rustyard MIT;
TOON (formato) MIT. Paquetes Alpine por paquete: kernel Linux y
BusyBox GPL-2.0, musl MIT, wpa_supplicant BSD, mupdf
AGPL-3.0-or-later, eza EUPL-1.2, helix MPL-2.0, ripgrep MIT OR
Unlicense, fd MIT OR Apache-2.0, firmware de wifi/graficos con
terminos de redistribucion de cada fabricante segun Alpine.
Codigo fuente correspondiente: https://alpinelinux.org (paquetes
y fuentes) y https://github.com/iglm/chase-os. Distribuir esta
ISO exige cumplir esas licencias (avisos y oferta de fuente).
EOF

# --- Secure Boot: sustituye cargador EFI + kernel + modulos por la
# cadena firmada de Ubuntu 24.04 LTS. Descarga los .deb oficiales de
# archive.ubuntu.com resolviendo la version vigente en el indice
# (noble + noble-updates, componente main) y verificando SHA-256 de
# cada paquete contra ese indice. Falla si algun binario EFI/kernel
# no trae tabla de firma Authenticode. Limite honesto: la firma se
# verifica presente y los .deb por SHA-256 contra el indice oficial;
# la validacion criptografica completa la hace el firmware al
# arrancar (db de Microsoft), no este script.
apply_secure_boot() {
  SB_TREE="$WORK_DIR/tree" SB_WORK="$WORK_DIR/sb" SB_EDITION="$EDITION" \
  SB_CMDLINE="$CMDLINE_BASE" python3 - <<'PYEOF'
import gzip, hashlib, os, pathlib, shutil, struct, subprocess, sys, urllib.request

tree = pathlib.Path(os.environ["SB_TREE"])
work = pathlib.Path(os.environ["SB_WORK"]); work.mkdir(parents=True, exist_ok=True)
edition = os.environ["SB_EDITION"]; cmdline = os.environ["SB_CMDLINE"]
BASE = "https://archive.ubuntu.com/ubuntu/"
RELEASE = os.environ.get("SB_UBUNTU_RELEASE", "noble")

def log(*a): print("==> Secure Boot:", *a, flush=True)
def die(msg): print("ERROR Secure Boot:", msg, file=sys.stderr); sys.exit(1)
def run(*a, **k): subprocess.check_call(a, **k)

def fetch_index(suite):
    url = f"{BASE}dists/{suite}/main/binary-amd64/Packages.gz"
    dest = work / f"Packages-{suite}.gz"
    if not dest.exists():
        log("descargando indice", url)
        urllib.request.urlretrieve(url, dest)
    pkgs = {}
    cur = {}
    for line in gzip.open(dest, "rt", errors="ignore"):
        if line.strip() == "":
            if "Package" in cur: pkgs[cur["Package"]] = cur
            cur = {}
        elif ": " in line and not line[0].isspace():
            k, v = line.rstrip("\n").split(": ", 1); cur[k] = v
    return pkgs

noble = fetch_index(RELEASE)
updates = fetch_index(RELEASE + "-updates")
# Kernel HWE vigente: linux-image-generic-hwe-24.04 depende del
# linux-image-<version>-generic exacto; los modulos van en el paquete
# linux-modules-<version>-generic de la misma version.
meta = updates.get("linux-image-generic-hwe-24.04") or die("sin metapaquete HWE en el indice")
image_pkg = None
for tok in meta.get("Depends", "").replace(",", " ").split():
    if tok.startswith("linux-image-") and tok.endswith("-generic"):
        image_pkg = tok; break
if not image_pkg: die("no pude resolver el kernel HWE desde " + meta.get("Depends", ""))
kver = image_pkg[len("linux-image-"):]
modules_pkg = "linux-modules-" + kver
wanted = {
    "shim-signed": noble,
    "grub-efi-amd64-signed": updates,
    image_pkg: updates,
    modules_pkg: updates,
}
root = work / "ubuntu-root"
if root.exists(): shutil.rmtree(root)
root.mkdir(parents=True)
versions = {}
for pkg, index in wanted.items():
    rec = index.get(pkg) or die(f"paquete {pkg} no esta en el indice oficial")
    versions[pkg] = rec["Version"]
    deb = work / rec["Filename"].split("/")[-1]
    if not deb.exists():
        log("descargando", pkg, rec["Version"], rec["Size"], "bytes")
        urllib.request.urlretrieve(BASE + rec["Filename"], deb)
    h = hashlib.sha256(deb.read_bytes()).hexdigest()
    if h != rec["SHA256"]:
        die(f"SHA-256 no coincide para {pkg}: esperado {rec['SHA256']}, obtenido {h}")
    log("SHA-256 OK:", pkg, rec["Version"])
    # Extraer .deb (ar + data.tar.*) sin dpkg: sirve en cualquier host.
    data = deb.read_bytes()
    if data[:8] != b"!<arch>\n": die(f"{deb} no es un .deb (ar) valido")
    off = 8; member = None
    while off < len(data):
        hdr = data[off:off + 60]
        name = hdr[0:16].decode().strip()
        size = int(hdr[48:58].decode().strip())
        if name.startswith("data.tar"):
            member = (name, data[off + 60:off + 60 + size]); break
        off += 60 + size + (size % 2)
    if not member: die(f"{deb} sin data.tar")
    tarball = work / (pkg + "-" + member[0])
    tarball.write_bytes(member[1])
    run("tar", "-xf", str(tarball), "-C", str(root))

def signed_pe(path):
    d = path.read_bytes()
    if d[:2] != b"MZ": return False
    pe = struct.unpack_from("<I", d, 0x3c)[0]
    magic = struct.unpack_from("<H", d, pe + 24)[0]
    dd = pe + 24 + (112 if magic == 0x20b else 96)
    cert_off, cert_sz = struct.unpack_from("<II", d, dd + 4 * 8)
    return cert_sz > 0

shim = next((root / "usr/lib/shim" / n for n in
             ("shimx64.efi.signed.latest", "shimx64.efi.signed", "shimx64.efi.dualsigned")
             if (root / "usr/lib/shim" / n).exists()), None) or die("shim firmado no encontrado")
grub = root / "usr/lib/grub/x86_64-efi-signed/grubx64.efi.signed"
mm = root / "usr/lib/shim/mmx64.efi"
kernel = root / f"boot/vmlinuz-{kver}"
for f, what in [(shim, "shim"), (grub, "GRUB"), (mm, "MokManager"), (kernel, "kernel")]:
    if not f.exists(): die(f"falta {what}: {f}")
    if not signed_pe(f): die(f"{what} SIN firma Authenticode: {f} (no se construye)")
    log(f"firma presente: {what} ({f.stat().st_size} bytes)")

# --- modloop con TODOS los modulos Ubuntu firmados (.ko.zst) ---
modroot = work / "modloop-root"
if modroot.exists(): shutil.rmtree(modroot)
(modroot / "modules").mkdir(parents=True)
shutil.copytree(root / f"lib/modules/{kver}", modroot / "modules" / kver)
depbase = work / "depbase"; (depbase / "lib").mkdir(parents=True, exist_ok=True)
link = depbase / "lib" / "modules"
if link.is_symlink() or link.exists(): link.unlink()
os.symlink(modroot / "modules", link)
run("depmod", "-b", str(depbase), kver)
modloop = work / "modloop-sb"
run("mksquashfs", str(modroot), str(modloop), "-comp", "xz", "-b", "131072",
    "-noappend", "-quiet")
log("modloop-sb:", modloop.stat().st_size, "bytes")

# --- initramfs Alpine con modulos Ubuntu (espejo de los Alpine +
# extras de arranque, cierre de dependencias; lo demas es built-in
# en el kernel Ubuntu: loop, squashfs, sd_mod, xhci, virtio...) ---
initrd = work / "initrd"
if initrd.exists(): shutil.rmtree(initrd)
initrd.mkdir(parents=True)
run("sh", "-c", f"gzip -dc '{tree}/boot/initramfs-lts' | (cd '{initrd}' && cpio -idm --quiet)")
alpine_kver = next((initrd / "lib/modules").iterdir()).name
alpine_mods = sorted(p.name[:-3] for p in (initrd / "lib/modules" / alpine_kver).rglob("*.ko"))
shutil.rmtree(initrd / "lib/modules")
dest = initrd / f"lib/modules/{kver}"; dest.mkdir(parents=True)
src = modroot / "modules" / kver
for f in ("modules.builtin", "modules.builtin.modinfo", "modules.order"):
    if (src / f).exists(): shutil.copy2(src / f, dest / f)
byname = {p.name[:-7]: p.relative_to(src) for p in src.rglob("*.ko.zst")}
deps = {}
for line in (src / "modules.dep").read_text().splitlines():
    if ":" in line:
        lhs, rhs = line.split(":", 1); deps[lhs.strip()] = rhs.split()
extras = ("uas usb-storage nvme nvme-core ahci virtio_pci virtio_blk "
          "e1000e simpledrm hid-generic usbhid mmc_block sdhci-pci "
          "rtsx_pci_sdmmc overlay isofs udf exfat ntfs3 btrfs xfs f2fs "
          "phram mtdblock nbd wireguard bonding bridge 8021q veth").split()
want = set()
for name in alpine_mods + extras:
    key = name.replace("-", "_")
    hit = byname.get(name) or byname.get(key) or next(
        (r for n, r in byname.items() if n.replace("-", "_") == key), None)
    if hit: want.add(str(hit))
queue = list(want)
while queue:
    for d in deps.get(queue.pop(), []):
        if d not in want: want.add(d); queue.append(d)
for rel in sorted(want):
    d = dest / rel; d.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src / rel, d)
depbase2 = work / "depbase2"; (depbase2 / "lib").mkdir(parents=True, exist_ok=True)
link2 = depbase2 / "lib" / "modules"
if link2.is_symlink() or link2.exists(): link2.unlink()
os.symlink(initrd / "lib/modules", link2)
run("depmod", "-b", str(depbase2), kver)
initramfs = work / "initramfs-sb"
with open(initramfs, "wb") as fh:
    p1 = subprocess.Popen(["find", ".", "-print0"], cwd=initrd, stdout=subprocess.PIPE)
    p2 = subprocess.Popen(["cpio", "--null", "-o", "-H", "newc", "--reproducible", "--quiet"],
                          cwd=initrd, stdin=p1.stdout, stdout=subprocess.PIPE)
    p3 = subprocess.Popen(["gzip", "-n", "-9"], stdin=p2.stdout, stdout=fh)
    p3.communicate()
    if p2.wait() != 0: die("cpio fallo empaquetando initramfs-sb")
log(f"initramfs-sb: {initramfs.stat().st_size} bytes, {len(want)} modulos Ubuntu")

# --- efi.img (ESP El Torito / GPT basdat): shim como BOOTX64.EFI ---
efi = work / "efi.img"
with open(efi, "wb") as fh: fh.truncate(16 * 1024 * 1024)
env = dict(os.environ, MTOOLS_SKIP_CHECK="1")
run("mformat", "-i", str(efi), "-v", "CHASEOS-EFI", "::", env=env)
for d in ("::/EFI", "::/EFI/boot", "::/EFI/ubuntu"):
    run("mmd", "-i", str(efi), d, env=env)
stub = work / "grub-stub.cfg"
stub.write_text("search --no-floppy --file /boot/grub/grub.cfg --set=root\n"
                "set prefix=($root)/boot/grub\n"
                "configfile /boot/grub/grub.cfg\n")
for s, d in [(shim, "::/EFI/boot/BOOTX64.EFI"), (grub, "::/EFI/boot/grubx64.efi"),
             (mm, "::/EFI/boot/mmx64.efi"), (stub, "::/EFI/boot/grub.cfg"),
             (stub, "::/EFI/ubuntu/grub.cfg")]:
    run("mcopy", "-i", str(efi), str(s), d, env=env)

# --- Sustituir en el arbol ISO ---
for old in ("boot/vmlinuz-lts", "boot/initramfs-lts", "boot/modloop-lts"):
    p = tree / old
    if p.exists(): p.unlink()
for old in tree.glob("boot/config-*"): old.unlink()
for old in tree.glob("boot/System.map-*"): old.unlink()
shutil.copy2(kernel, tree / f"boot/vmlinuz-{kver}")
cfg = root / f"boot/config-{kver}"
if cfg.exists(): shutil.copy2(cfg, tree / f"boot/config-{kver}")
shutil.copy2(initramfs, tree / "boot/initramfs-sb")
shutil.copy2(modloop, tree / "boot/modloop-sb")
shutil.copy2(efi, tree / "boot/grub/efi.img")
eb = tree / "efi/boot"; eb.mkdir(parents=True, exist_ok=True)
for old in eb.iterdir(): old.unlink()
shutil.copy2(shim, eb / "bootx64.efi")
shutil.copy2(grub, eb / "grubx64.efi")
shutil.copy2(mm, eb / "mmx64.efi")
shutil.copy2(stub, eb / "grub.cfg")
# El GRUB firmado de Ubuntu busca su config en el prefijo /EFI/ubuntu
# sobre el dispositivo raiz, que en El Torito puede ser el propio CD
# (ISO9660): el stub tambien va en el arbol ISO, no solo en efi.img.
eu = tree / "EFI/ubuntu"; eu.mkdir(parents=True, exist_ok=True)
shutil.copy2(stub, eu / "grub.cfg")

cmd = cmdline.replace("usb-storage", "usb-storage,uas")
if edition == "desktop":
    entries = [("escritorio liviano", "desktop", 5), ("solo terminal", "terminal", None)]
    grub_cfg = "set timeout=5\nset default=0\n\n" + "\n".join(
        f'menuentry "ChaseOS live - {label} (Secure Boot)" {{\n'
        f"linux\t/boot/vmlinuz-{kver} {cmd} chaseos.mode={mode}\n"
        f"initrd\t/boot/initramfs-sb\n}}\n" for label, mode, _ in entries)
    sys_cfg = ("TIMEOUT 50\nPROMPT 1\nDEFAULT chaseos-desktop\n\n" + "\n".join(
        f"LABEL chaseos-{mode}\nMENU LABEL ChaseOS live - {label}\n"
        f"KERNEL /boot/vmlinuz-{kver}\nINITRD /boot/initramfs-sb\n"
        f"APPEND {cmd} chaseos.mode={mode}\n" for label, mode, _ in entries))
else:
    grub_cfg = ("set timeout=3\n\n"
                'menuentry "ChaseOS live - solo terminal (Secure Boot)" {\n'
                f"linux\t/boot/vmlinuz-{kver} {cmd} chaseos.mode=terminal\n"
                "initrd\t/boot/initramfs-sb\n}\n")
    sys_cfg = ("TIMEOUT 30\nPROMPT 1\nDEFAULT chaseos\n\n"
               "LABEL chaseos\n"
               "MENU LABEL ChaseOS live - solo terminal (probar sin instalar)\n"
               f"KERNEL /boot/vmlinuz-{kver}\nINITRD /boot/initramfs-sb\n"
               f"APPEND {cmd} chaseos.mode=terminal\n")
(tree / "boot/grub/grub.cfg").write_text(grub_cfg)
(tree / "boot/syslinux/syslinux.cfg").write_text(sys_cfg)

readme = tree / "README-CHASEOS.txt"
with open(readme, "a") as fh:
    fh.write(f"""
Secure Boot (esta edicion): cadena firmada estandar Linux.
  EFI/boot/BOOTX64.EFI = shim (shim-signed {versions['shim-signed']},
    firmado Microsoft UEFI CA 2011)
  grubx64.efi = GRUB (grub-efi-amd64-signed {versions['grub-efi-amd64-signed']},
    firmado Canonical Ltd. Secure Boot Signing 2022 v1)
  boot/vmlinuz-{kver} = kernel Ubuntu ({image_pkg} {versions[image_pkg]},
    firmado Canonical; modulos firmados en boot/modloop-sb)
  Fuente oficial: https://archive.ubuntu.com/ubuntu/ (paquetes .deb
  verificados por SHA-256 contra el indice del archivo Ubuntu).
  Licencias: shim BSD-2-Clause, GRUB GPL-3.0-or-later, kernel y
  modulos GPL-2.0; codigo fuente correspondiente en
  archive.ubuntu.com y https://kernel.org. El userspace sigue siendo
  Alpine Linux diskless + Chase (MIT).
  No necesitas desactivar Secure Boot para arrancar esta ISO en modo
  live. La instalacion a disco todavia no instala esta cadena
  firmada: no prometas arranque Secure Boot del sistema instalado.
""")
log("cadena Secure Boot aplicada:", versions)
PYEOF
}

if [ "$SECURE_BOOT" = 1 ]; then
  need_cmd python3; need_cmd depmod; need_cmd mformat; need_cmd mmd
  need_cmd mcopy; need_cmd mksquashfs; need_cmd cpio
  log "Secure Boot: cadena firmada Ubuntu (shim Microsoft -> GRUB/kernel Canonical)"
  apply_secure_boot
  EFI_LOAD_SIZE=32768
fi

log "Reconstruyendo ISO hibrida BIOS+UEFI con xorriso"
xorriso -as mkisofs \
  -o "$OUT_DIR/.$ISO_NAME.part" \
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
  -no-emul-boot -boot-load-size "$EFI_LOAD_SIZE" \
  -isohybrid-gpt-basdat \
  -r -J "$WORK_DIR/tree" >/dev/null 2>&1 \
  || { rm -f "$OUT_DIR/.$ISO_NAME.part"; die "xorriso fallo reconstruyendo la ISO; no quedo ISO a medias. Siguiente paso: revisa espacio en disco y vuelve a correr."; }
mv "$OUT_DIR/.$ISO_NAME.part" "$OUT_DIR/$ISO_NAME"

size=$(wc -c < "$OUT_DIR/$ISO_NAME" | tr -d ' ')
hash=$(sha256sum "$OUT_DIR/$ISO_NAME" | awk '{print $1}')
printf '%s  %s\n' "$hash" "$ISO_NAME" > "$OUT_DIR/.$ISO_NAME.sha256.part" && mv "$OUT_DIR/.$ISO_NAME.sha256.part" "$OUT_DIR/$ISO_NAME.sha256"
log "ISO lista: $OUT_DIR/$ISO_NAME"
log "Edicion: $EDITION | Tamano: $size bytes | SHA-256: $hash"
