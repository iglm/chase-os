#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM
mkdir -p "$TMP/data/config" "$TMP/data/cerebro"
printf '%s\n' 'CHASE_LANG=es' > "$TMP/data/config/chase.env"
cat > "$TMP/fake-chase" <<'FAKE'
#!/bin/sh
printf 'ARGS=%s\nDATA=%s\nROLE=%s\nKIND=%s\n' "$*" "$CHASE_PORTABLE_DIR" "$CHASE_TELEGRAM_ROLE" "$CHASE_INSTANCE_KIND"
FAKE
chmod +x "$TMP/fake-chase" "$ROOT/rootfs/usr/local/bin/chase-usb-init"
out=$(CHASE_USB_DATA="$TMP/data" CHASE_BIN="$TMP/fake-chase" "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat)
printf '%s\n' "$out" | grep -q 'ROLE=standby'
printf '%s\n' "$out" | grep -q 'KIND=usb-os'
out=$(CHASE_USB_DATA="$TMP/data" CHASE_BIN="$TMP/fake-chase" "$ROOT/rootfs/usr/local/bin/chase-usb-init" telegram)
printf '%s\n' "$out" | grep -q 'ARGS=-telegram'
printf '%s\n' "$out" | grep -q 'ROLE=active'
CHASE_USB_DATA="$TMP/data" CHASE_USB_DRY_RUN=1 "$ROOT/rootfs/usr/local/bin/chase-usb-init" desktop | grep -q 'MODE=desktop'
sh "$ROOT/scripts/build-overlay.sh" "$TMP/fake-chase" "$TMP/chaseusb.apkovl.tar.gz" >/dev/null
tar -tzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q './usr/local/bin/chase$'
tar -tzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q './etc/inittab$'
tar -tzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q './etc/runlevels/default/local$'
# Live installer: plan-only by default, Windows-aware, space-gated.
printf 'sda 500G disk\nsda1 512M part vfat EFI\nsda2 400G part ntfs\n' > "$TMP/lsblk.txt"
printf '32' > "$TMP/free.txt"
printf 'no' > "$TMP/hib.txt"
printf 'si' > "$TMP/uefi.txt"
INST_ENV="CHASE_INSTALL_LSBLK_FILE=$TMP/lsblk.txt CHASE_INSTALL_FREE_FILE=$TMP/free.txt CHASE_INSTALL_HIBERNACION_FILE=$TMP/hib.txt CHASE_INSTALL_UEFI_FILE=$TMP/uefi.txt"
env $INST_ENV "$ROOT/rootfs/usr/local/bin/chase-install" junto | grep -q 'LISTO PARA INSTALAR JUNTO A WINDOWS'
printf '0' > "$TMP/free.txt"
if env $INST_ENV "$ROOT/rootfs/usr/local/bin/chase-install" junto >/dev/null; then echo "junto sin espacio debio fallar" >&2; exit 1; fi
printf '32' > "$TMP/free.txt"
"$ROOT/rootfs/usr/local/bin/chase-install" probar | grep -q 'PROBAR SIN INSTALAR'
"$ROOT/rootfs/usr/local/bin/chase-install" todo | grep -q 'BORRA todo el disco'
if "$ROOT/rootfs/usr/local/bin/chase-install" ejecutar todo 2>/dev/null; then echo "ejecutar sin activacion debio bloquear" >&2; exit 1; fi
tar -tzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q './usr/local/bin/chase-install$'
echo "usb-os tests ok"

# --- Reparacion 2026-12-16 (orden de Lucas: tocar los OS) ---
# La ISO precarga la version fijada en manifiesto.env y verifica
# el tarball contra SHA256SUMS.txt de la release.
grep -q 'MANIFIESTO_CHASE' "$ROOT/scripts/build-iso.sh"
grep -q 'SHA256SUMS.txt' "$ROOT/scripts/build-iso.sh"
grep -q "proto '=https'" "$ROOT/scripts/build-iso.sh"
if grep -q '0.22.3' "$ROOT/scripts/build-iso.sh"; then echo "version vieja en build-iso" >&2; exit 1; fi
# Overlay con manifiesto SHA-256 y chase-install ejecutable dentro.
[ -f "$TMP/chaseusb.apkovl.tar.gz.sha256" ]
(cd "$TMP" && sha256sum -c chaseusb.apkovl.tar.gz.sha256 >/dev/null)
tar -tvzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q 'rwxr-xr-x.*./usr/local/bin/chase-install$'
# Plan exacto con guardas EFI/MSR/BitLocker/respaldo.
env $INST_ENV "$ROOT/rootfs/usr/local/bin/chase-install" junto | grep -q 'PLAN EXACTO'
env $INST_ENV "$ROOT/rootfs/usr/local/bin/chase-install" junto | grep -q 'BitLocker'
"$ROOT/rootfs/usr/local/bin/chase-install" todo | grep -q 'EFI y MSR'
# Config de secretos cerrada 0700 tras init.
[ "$(stat -c %a "$TMP/data/config")" = 700 ]
# Fallback RAM declarado en el propio init (sin parche awk obligatorio).
grep -q 'CHASE_LIVE_RAM_FALLBACK' "$ROOT/rootfs/usr/local/bin/chase-usb-init"
echo "reparacion chaseos tests ok"
# Etapa 2 Fase B: asistente y manifiesto presentes.
sh -n "$ROOT/rootfs/usr/local/bin/chase-asistente"
grep -q '7api' "$ROOT/rootfs/usr/local/bin/chase-asistente"
grep -q 'manifiesto.env' "$ROOT/docs/manifiesto-artefactos.md"
grep -q 'manifiesto.env' "$ROOT/docs/manifiesto-artefactos.en.md"
echo "etapa2 faseb tests ok"

# --- Frente 8 (2026-12-17): manifiesto con caducidad, preflight solo
# lectura y CHASEDATA por UUID/manifiesto ---
# Manifiesto: la version NO se fija en el test (cada subida de version
# rompia CI); se lee de manifiesto.env, se valida su forma y se exige
# coherencia: buildinfo hermano si esta al lado, caducidad posterior
# a la fecha y estado acorde a si la ISO publicada es la fijada.
manifiesto_valor() { # clave
  awk -F= -v k="$1" '$1 == k {sub(/^[^=]*=/, ""); gsub(/[ \r]/, ""); print; exit}' "$ROOT/manifiesto.env"
}
M_CHASE=$(manifiesto_valor CHASE_VERSION)
M_ISO=$(manifiesto_valor ISO_PUBLICADA_CHASE_VERSION)
M_APK=$(manifiesto_valor CHASE_APK_VERSION)
M_FECHA=$(manifiesto_valor MANIFIESTO_FECHA)
M_CADUCA=$(manifiesto_valor MANIFIESTO_CADUCA)
printf '%s\n' "$M_CHASE" | grep -Eq '^[0-9]+\.[0-9]+(\.[0-9]+)?$'
printf '%s\n' "$M_ISO" | grep -Eq '^[0-9]+\.[0-9]+(\.[0-9]+)?$'
printf '%s\n' "$M_FECHA" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
printf '%s\n' "$M_CADUCA" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
[ "$M_CADUCA" \> "$M_FECHA" ]
if [ -f "$ROOT/../chase/internal/buildinfo/buildinfo.go" ]; then
  grep -q "Version = \"$M_CHASE\"" "$ROOT/../chase/internal/buildinfo/buildinfo.go"
fi
# Verificar manifiesto real en su fecha: vigente solo si la ISO
# publicada trae la version fijada; si no, obsoleto declarado.
if [ "$M_ISO" = "$M_CHASE" ]; then
  CHASEOS_HOY="$M_FECHA" sh "$ROOT/scripts/build-iso.sh" --verificar-manifiesto >"$TMP/man.txt" 2>"$TMP/man.err"
  grep -q '^MANIFIESTO_ESTADO=vigente$' "$TMP/man.txt"
else
  if CHASEOS_HOY="$M_FECHA" sh "$ROOT/scripts/build-iso.sh" --verificar-manifiesto >"$TMP/man.txt" 2>"$TMP/man.err"; then
    echo "manifiesto con ISO publicada distinta debio declarar obsoleto" >&2; exit 1; fi
  grep -q '^MANIFIESTO_ESTADO=obsoleto$' "$TMP/man.txt"
  grep -q 'AVISO OBSOLETO.*ISO publicada' "$TMP/man.err"
fi
grep -Fxq "CHASE_VERSION=$M_CHASE" "$TMP/man.txt"
grep -Fxq "ISO_PUBLICADA_CHASE_VERSION=$M_ISO" "$TMP/man.txt"
# Fixtures: obsoleto por ISO distinta, vencido y vigente, sin tocar
# el manifiesto real ni depender de la version del dia.
printf 'CHASE_VERSION=9.9.9\nALPINE_VERSION=3.25.1\nISO_PUBLICADA_CHASE_VERSION=0.0.1\nMANIFIESTO_FECHA=2026-12-17\nMANIFIESTO_CADUCA=2026-12-24\n' > "$TMP/manifiesto-obsoleto.env"
if CHASEOS_MANIFIESTO="$TMP/manifiesto-obsoleto.env" CHASEOS_HOY=2026-12-17 sh "$ROOT/scripts/build-iso.sh" --verificar-manifiesto >"$TMP/man.txt" 2>"$TMP/man.err"; then
  echo "fixture con ISO distinta debio declarar obsoleto" >&2; exit 1; fi
grep -q '^MANIFIESTO_ESTADO=obsoleto$' "$TMP/man.txt"
grep -q 'AVISO OBSOLETO.*ISO publicada' "$TMP/man.err"
printf 'CHASE_VERSION=9.9.9\nALPINE_VERSION=3.25.1\nISO_PUBLICADA_CHASE_VERSION=9.9.9\nMANIFIESTO_FECHA=2026-12-10\nMANIFIESTO_CADUCA=2026-12-16\n' > "$TMP/manifiesto-vencido.env"
if CHASEOS_MANIFIESTO="$TMP/manifiesto-vencido.env" CHASEOS_HOY=2026-12-17 sh "$ROOT/scripts/build-iso.sh" --verificar-manifiesto >/dev/null 2>"$TMP/man2.err"; then
  echo "manifiesto vencido debio fallar" >&2; exit 1; fi
grep -q 'AVISO OBSOLETO.*vencio' "$TMP/man2.err"
printf 'CHASE_VERSION=9.9.9\nALPINE_VERSION=3.25.1\nISO_PUBLICADA_CHASE_VERSION=9.9.9\nMANIFIESTO_FECHA=2026-12-17\nMANIFIESTO_CADUCA=2026-12-24\n' > "$TMP/manifiesto-vigente.env"
CHASEOS_MANIFIESTO="$TMP/manifiesto-vigente.env" CHASEOS_HOY=2026-12-17 sh "$ROOT/scripts/build-iso.sh" --verificar-manifiesto >"$TMP/man.txt" 2>"$TMP/man.err"
grep -q '^MANIFIESTO_ESTADO=vigente$' "$TMP/man.txt"
# El manifiesto viaja en el overlay.
tar -tzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q './usr/local/share/chaseos/manifiesto.env$'

# Preflight junto listo + plan exportable atomico, solo lectura.
env $INST_ENV "$ROOT/rootfs/usr/local/bin/chase-install" preflight junto \
  --exportar "$TMP/plan.txt" > "$TMP/pre.txt"
grep -q '^SOLO_LECTURA=si$' "$TMP/plan.txt"
grep -q '^RESULTADO=LISTO$' "$TMP/plan.txt"
grep -q '^ESP_CANTIDAD=1$' "$TMP/plan.txt"
[ ! -e "$TMP/plan.txt.part.$$" ]
# Bloqueo hibernacion.
printf 'si' > "$TMP/hib.txt"
if env $INST_ENV "$ROOT/rootfs/usr/local/bin/chase-install" preflight junto >"$TMP/pre.txt" 2>/dev/null; then
  echo "hibernacion debio bloquear" >&2; exit 1; fi
grep -q '^BLOQUEO=HIBERNACION:' "$TMP/pre.txt"
grep -q '^RESULTADO=BLOQUEADO$' "$TMP/pre.txt"
printf 'no' > "$TMP/hib.txt"
# Bloqueo BitLocker por fstype.
printf 'sda 500G disk\nsda1 512M part vfat EFI\nsda2 400G part BitLocker\n' > "$TMP/lsblk-bit.txt"
if CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk-bit.txt" CHASE_INSTALL_FREE_FILE="$TMP/free.txt" \
   CHASE_INSTALL_HIBERNACION_FILE="$TMP/hib.txt" CHASE_INSTALL_UEFI_FILE="$TMP/uefi.txt" \
   "$ROOT/rootfs/usr/local/bin/chase-install" preflight junto >"$TMP/pre.txt" 2>/dev/null; then
  echo "BitLocker debio bloquear" >&2; exit 1; fi
grep -q '^BLOQUEO=BITLOCKER:' "$TMP/pre.txt"
# Bloqueo sin ESP y ESP ambigua/pequena.
printf 'sda 500G disk\nsda2 400G part ntfs\n' > "$TMP/lsblk-noesp.txt"
CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk-noesp.txt" CHASE_INSTALL_FREE_FILE="$TMP/free.txt" \
  CHASE_INSTALL_HIBERNACION_FILE="$TMP/hib.txt" CHASE_INSTALL_UEFI_FILE="$TMP/uefi.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-install" preflight junto >"$TMP/pre.txt" 2>/dev/null || true
grep -q '^BLOQUEO=SIN_ESP:' "$TMP/pre.txt"
printf 'sda 500G disk\nsda1 512M part vfat EFI\nsdb 250G disk\nsdb1 512M part vfat EFI\nsda2 400G part ntfs\n' > "$TMP/lsblk-2esp.txt"
CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk-2esp.txt" CHASE_INSTALL_FREE_FILE="$TMP/free.txt" \
  CHASE_INSTALL_HIBERNACION_FILE="$TMP/hib.txt" CHASE_INSTALL_UEFI_FILE="$TMP/uefi.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-install" preflight junto >"$TMP/pre.txt" 2>/dev/null || true
grep -q '^BLOQUEO=AMBIGUO_ESP:' "$TMP/pre.txt"
printf 'sda 500G disk\nsda1 32M part vfat EFI\nsda2 400G part ntfs\n' > "$TMP/lsblk-espchica.txt"
CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk-espchica.txt" CHASE_INSTALL_FREE_FILE="$TMP/free.txt" \
  CHASE_INSTALL_HIBERNACION_FILE="$TMP/hib.txt" CHASE_INSTALL_UEFI_FILE="$TMP/uefi.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-install" preflight junto >"$TMP/pre.txt" 2>/dev/null || true
grep -q '^BLOQUEO=ESP_PEQUENA:' "$TMP/pre.txt"
# Ambiguo: Windows en dos discos y dos CHASEDATA (con UUID en fixture
# extendido nombre tamano tipo fstype etiqueta uuid parttype montaje).
printf 'sda 500G disk\nsda1 512M part vfat EFI\nsda2 400G part ntfs\nsdb 250G disk\nsdb1 200G part ntfs\n' > "$TMP/lsblk-2win.txt"
CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk-2win.txt" CHASE_INSTALL_FREE_FILE="$TMP/free.txt" \
  CHASE_INSTALL_HIBERNACION_FILE="$TMP/hib.txt" CHASE_INSTALL_UEFI_FILE="$TMP/uefi.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-install" preflight junto >"$TMP/pre.txt" 2>/dev/null || true
grep -q '^BLOQUEO=AMBIGUO_WINDOWS:' "$TMP/pre.txt"
printf 'sda 500G disk\nsda1 512M part vfat EFI uuid-esp c12a7328-f81f-11d2-ba4b-00a0c93ec93b /boot/efi\nsda2 400G part ntfs\nsdc 64G disk\nsdc1 32G part ext4 CHASEDATA 1111-aaaa x /media/a\nsdd 64G disk\nsdd1 32G part ext4 CHASEDATA 2222-bbbb x /media/b\n' > "$TMP/lsblk-2cd.txt"
CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk-2cd.txt" CHASE_INSTALL_FREE_FILE="$TMP/free.txt" \
  CHASE_INSTALL_HIBERNACION_FILE="$TMP/hib.txt" CHASE_INSTALL_UEFI_FILE="$TMP/uefi.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-install" preflight junto >"$TMP/pre.txt" 2>/dev/null || true
grep -q '^BLOQUEO=AMBIGUO_CHASEDATA:.*1111-aaaa,2222-bbbb' "$TMP/pre.txt"
# Formato real lsblk -P tambien parsea.
printf 'NAME="sda" SIZE="500G" TYPE="disk" FSTYPE="" LABEL="" UUID="" PARTTYPE="" MOUNTPOINT=""\nNAME="sda1" SIZE="512M" TYPE="part" FSTYPE="vfat" LABEL="" UUID="ABCD-1234" PARTTYPE="c12a7328-f81f-11d2-ba4b-00a0c93ec93b" MOUNTPOINT=""\nNAME="sda2" SIZE="400G" TYPE="part" FSTYPE="ntfs" LABEL="Windows" UUID="u2" PARTTYPE="" MOUNTPOINT=""\n' > "$TMP/lsblk-p.txt"
CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk-p.txt" CHASE_INSTALL_FREE_FILE="$TMP/free.txt" \
  CHASE_INSTALL_HIBERNACION_FILE="$TMP/hib.txt" CHASE_INSTALL_UEFI_FILE="$TMP/uefi.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-install" preflight junto | grep -q '^RESULTADO=LISTO$'
# Preflight todo: ambiguo sin disco nombrado, listo nombrandolo.
printf 'sda 500G disk\nsdb 64G disk\n' > "$TMP/lsblk-2discos.txt"
CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk-2discos.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-install" preflight todo >"$TMP/pre.txt" 2>/dev/null || true
grep -q '^BLOQUEO=AMBIGUO_DISCO:' "$TMP/pre.txt"
CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk-2discos.txt" CHASE_INSTALL_DISCO=/dev/sda \
  "$ROOT/rootfs/usr/local/bin/chase-install" preflight todo | grep -q '^RESULTADO=LISTO$'

# CHASEDATA por UUID/manifiesto, no solo etiqueta.
mkdir -p "$TMP/p1" "$TMP/p2" "$TMP/ram"
printf '%s 1111-aaaa CHASEDATA ext4\n%s 2222-bbbb CHASEDATA ext4\n' "$TMP/p1" "$TMP/p2" > "$TMP/blkid.txt"
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid.txt" CHASE_USB_RAM_DIR="$TMP/ram" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>/dev/null)
printf '%s\n' "$out" | grep -q "^DATA=$TMP/ram\$"
printf '%s\n' "$out" | grep -q '^MANIFIESTO=ram-declarada$'
# Pin por UUID elige la exacta; dry-run no escribe manifiesto.
out=$(CHASEDATA_UUID=2222-bbbb CHASE_USB_BLKID_FILE="$TMP/blkid.txt" CHASE_USB_RAM_DIR="$TMP/ram" \
  CHASE_USB_DRY_RUN=1 "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>/dev/null)
printf '%s\n' "$out" | grep -q "^DATA=$TMP/p2\$"
printf '%s\n' "$out" | grep -q '^UUID=2222-bbbb$'
[ ! -f "$TMP/p2/chaseos-manifiesto.env" ]
# Adopcion real: escribe manifiesto con el UUID; segundo arranque verifica.
printf '%s 1111-aaaa CHASEDATA ext4\n' "$TMP/p1" > "$TMP/blkid1.txt"
mkdir -p "$TMP/p1/config"; printf 'X=1\n' > "$TMP/p1/config/chase.env"
CHASE_USB_BLKID_FILE="$TMP/blkid1.txt" CHASE_USB_RAM_DIR="$TMP/ram" CHASE_BIN=/bin/true \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" shell </dev/null >/dev/null 2>&1 || true
grep -q '^CHASEDATA_UUID=1111-aaaa$' "$TMP/p1/chaseos-manifiesto.env"
grep -q '^FORMATO=1$' "$TMP/p1/chaseos-manifiesto.env"
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid1.txt" CHASE_USB_RAM_DIR="$TMP/ram" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>/dev/null)
printf '%s\n' "$out" | grep -q '^MANIFIESTO=verificado$'
# Clon: mismo contenido, otro UUID -> rechazo a RAM.
printf '%s 9999-zzzz CHASEDATA ext4\n' "$TMP/p1" > "$TMP/blkid-clon.txt"
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid-clon.txt" CHASE_USB_RAM_DIR="$TMP/ram" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>/dev/null)
printf '%s\n' "$out" | grep -q "^DATA=$TMP/ram\$"
# Etiqueta sobre datos ajenos sin manifiesto -> rechazo.
mkdir -p "$TMP/p3"; printf 'hola\n' > "$TMP/p3/fotos.txt"
printf '%s 3333-cccc CHASEDATA ext4\n' "$TMP/p3" > "$TMP/blkid3.txt"
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid3.txt" CHASE_USB_RAM_DIR="$TMP/ram" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>/dev/null)
printf '%s\n' "$out" | grep -q "^DATA=$TMP/ram\$"
# Sin UUID -> rechazo.
printf '%s - CHASEDATA ext4\n' "$TMP/p2" > "$TMP/blkid-sin.txt"
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid-sin.txt" CHASE_USB_RAM_DIR="$TMP/ram" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>/dev/null)
printf '%s\n' "$out" | grep -q "^DATA=$TMP/ram\$"
echo "frente8 chaseos tests ok"

# --- Frente P1 instaladores: semaforo probar sin tocar disco ---
sh -n "$ROOT/rootfs/usr/local/bin/chase-semaforo"
printf '32' > "$TMP/free.txt"
out=$(env $INST_ENV "$ROOT/rootfs/usr/local/bin/chase-semaforo")
printf '%s\n' "$out" | grep -q '^SEMAFORO_PROBAR=VERDE$'
printf '%s\n' "$out" | grep -q '^SEMAFORO_JUNTO=AMARILLO$'
printf '%s\n' "$out" | grep -q '^SEMAFORO_TODO=ROJO$'
printf '%s\n' "$out" | grep -q '^SOLO_LECTURA=si$'
printf '0' > "$TMP/free.txt"
out=$(env $INST_ENV "$ROOT/rootfs/usr/local/bin/chase-semaforo")
printf '%s\n' "$out" | grep -q '^SEMAFORO_PROBAR=VERDE$'
printf '%s\n' "$out" | grep -q '^SEMAFORO_JUNTO=ROJO$'
printf '%s\n' "$out" | grep -q 'ESPACIO'
# El semaforo y el asistente viajan ejecutables en el overlay.
sh "$ROOT/scripts/build-overlay.sh" "$TMP/fake-chase" "$TMP/chaseusb.apkovl.tar.gz" >/dev/null
tar -tvzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q 'rwxr-xr-x.*./usr/local/bin/chase-semaforo$'
tar -tvzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q 'rwxr-xr-x.*./usr/local/bin/chase-asistente$'
grep -q 'chase-semaforo' "$ROOT/docs/probar-sin-tocar-disco.md"
grep -q 'chase-semaforo' "$ROOT/docs/try-without-touching-disk.en.md"
echo "semaforo p1 tests ok"

# --- Docs vigentes sincronizados con manifiesto.env ---
# README/ISO/vision (ES+EN) nombran la ISO publicada vigente y ninguna
# version chaseos-X.Y.Z distinta de ISO_PUBLICADA_CHASE_VERSION; si el
# manifiesto sube sin sincronizar los docs, esta compuerta lo caza.
# (CHANGELOG queda fuera: es historia y conserva versiones viejas.)
for doc in README.md README.en.md docs/iso-booteable.md \
  docs/iso-booteable.en.md docs/vision.md docs/vision.en.md; do
  versiones=$(grep -Eo 'chaseos-[0-9]+\.[0-9]+(\.[0-9]+)?' "$ROOT/$doc" | sort -u || true)
  for v in $versiones; do
    if [ "$v" != "chaseos-$M_ISO" ]; then
      echo "doc desincronizado: $doc nombra $v, manifiesto publica chaseos-$M_ISO" >&2
      exit 1
    fi
  done
done
grep -Eq "chaseos-$M_ISO(-debian)?-x86_64\\.iso" "$ROOT/docs/iso-booteable.md"
grep -Eq "chaseos-$M_ISO(-debian)?-x86_64\\.iso" "$ROOT/docs/iso-booteable.en.md"
# Anti-desfase vitrina M-386: la pagina nombra el agente del manifiesto
# (CHASE_APK_VERSION) y la ISO publicada, y declara el precargado.
grep -q "Chase v$M_APK" "$ROOT/site/index.html"
if grep -qi 'no publica releases propias\|publishes no releases of its own' \
  "$ROOT/README.md" "$ROOT/README.en.md"; then
  echo "README niega la release propia de ISO que si existe" >&2; exit 1
fi
# ChaseOS vX debe ser la ISO publicada; Chase vX suelto puede ir por
# delante (p. ej. Chase v0.53 con ISO ChaseOS v0.52 que trae Chase
# v0.52 precargado): son versiones distintas y no se mezclan, pero
# nombrar el agente nuevo no desincroniza la ISO.
for doc in README.md README.en.md docs/vision.md docs/vision.en.md; do
  versiones=$(grep -Eo "ChaseOS v[0-9]+\.[0-9]+(\.[0-9]+)?" "$ROOT/$doc" | grep -Eo "v[0-9]+\.[0-9]+(\.[0-9]+)?" | sort -u || true)
  for v in $versiones; do
    if [ "$v" != "v$M_ISO" ]; then
      echo "doc desincronizado: $doc nombra ChaseOS $v, manifiesto publica v$M_ISO" >&2
      exit 1
    fi
  done
done
echo "docs sincronizados con manifiesto tests ok"

# --- Revision ZIP 2026-12-17: latest.json, tarjeta, etapa4,
# persistencia segura y sync al reconectar ---
# latest.json generado solo desde manifiesto.env y coherente en CI.
sh -n "$ROOT/scripts/generar-latest.sh"
sh "$ROOT/scripts/generar-latest.sh" --check >/dev/null
grep -q "\"version\": \"$M_ISO\"" "$ROOT/site/latest.json"
grep -q "\"chase_version\": \"$M_CHASE\"" "$ROOT/site/latest.json"
grep -Eq 'chaseos-'"$M_ISO"'(-debian)?-x86_64\.iso' "$ROOT/site/latest.json"
grep -q 'secureboot_asset": false' "$ROOT/site/latest.json"
# La pagina lee latest.json y su respaldo estatico dice lo mismo que
# el manifiesto; ningun enlace al APK de latest (404) ni ISO vieja.
grep -q "fetch('latest.json')" "$ROOT/site/index.html"
grep -q 'data-latest-iso-desktop' "$ROOT/site/index.html"
# Anti-desfase M-386: la pagina consulta la API de GitHub y avisa si hay
# release mas nueva que la estatica, recableando enlaces a assets reales.
grep -q 'api.github.com/repos/iglm/chase/releases/latest' "$ROOT/site/index.html"
grep -q 'api.github.com/repos/iglm/chase-os/releases' "$ROOT/site/index.html"
grep -q 'data-chase-asset' "$ROOT/site/index.html"
grep -q 'aviso-desfase' "$ROOT/site/index.html"
if grep -q 'releases/latest/download/Chase.apk' "$ROOT/site/index.html"; then
  echo "pagina enlaza el APK de latest que da 404" >&2; exit 1; fi
grep -q "releases/download/v$M_APK/Chase.apk" "$ROOT/site/index.html"
grep -q "\"version\": \"$M_APK\"" "$ROOT/site/latest.json"
for doc in site/index.html docs/tarjeta-usb.md docs/usb-card.en.md; do
  versiones=$(grep -Eo 'chaseos-[0-9]+\.[0-9]+(\.[0-9]+)?' "$ROOT/$doc" | sort -u || true)
  for v in $versiones; do
    [ "$v" = "chaseos-$M_ISO" ] || { echo "$doc nombra $v, manifiesto publica chaseos-$M_ISO" >&2; exit 1; }
  done
done
grep -q 'generar-latest.sh --check' "$ROOT/.github/workflows/ci.yml"
grep -q 'generar-latest.sh out/latest.json' "$ROOT/.github/workflows/release-iso.yml"
# Generador con manifiesto fixture obsoleto: estado declarado, sin
# depender de la version del dia.
printf 'CHASE_VERSION=9.9.9\nALPINE_VERSION=3.25.1\nISO_PUBLICADA_CHASE_VERSION=0.0.1\nMANIFIESTO_FECHA=2026-12-17\nMANIFIESTO_CADUCA=2026-12-24\nISO_DESKTOP_SHA256=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa\nISO_DESKTOP_BYTES=1\nISO_TERMINAL_SHA256=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\nISO_TERMINAL_BYTES=2\nCHASE_APK_VERSION=0.0.1\n' > "$TMP/manifiesto-latest.env"
CHASEOS_MANIFIESTO="$TMP/manifiesto-latest.env" sh "$ROOT/scripts/generar-latest.sh" "$TMP/latest.json" >/dev/null
grep -q '"estado": "obsoleto"' "$TMP/latest.json"
grep -q '"version": "0.0.1"' "$TMP/latest.json"
# Pin atomico (reparacion 2026-12-18): fijar Chase nuevo NO rompe CI
# ni sube ISO_PUBLICADA antes de que la ISO exista. Antes el commit
# "pin" editaba manifiesto.env sin regenerar latest.json y CI fallaba
# con correo de error en cada release.
sh -n "$ROOT/scripts/pin-chase.sh"
cp "$TMP/manifiesto-latest.env" "$TMP/manifiesto-pin.env"
sed -i 's/^CHASE_VERSION=.*/CHASE_VERSION=0.0.1/' "$TMP/manifiesto-pin.env"
CHASEOS_MANIFIESTO="$TMP/manifiesto-pin.env" sh "$ROOT/scripts/generar-latest.sh" "$TMP/latest-pin.json" >/dev/null
CHASEOS_MANIFIESTO="$TMP/manifiesto-pin.env" CHASEOS_LATEST_SALIDA="$TMP/latest-pin.json" \
  sh "$ROOT/scripts/pin-chase.sh" 9.9.9 2026-12-19 >/dev/null
grep -Fxq 'CHASE_VERSION=9.9.9' "$TMP/manifiesto-pin.env"
grep -Fxq 'ISO_PUBLICADA_CHASE_VERSION=0.0.1' "$TMP/manifiesto-pin.env"
grep -Fxq 'MANIFIESTO_FECHA=2026-12-19' "$TMP/manifiesto-pin.env"
grep -Fxq 'MANIFIESTO_CADUCA=2026-12-26' "$TMP/manifiesto-pin.env"
grep -q '"chase_version": "9.9.9"' "$TMP/latest-pin.json"
grep -q '"version": "0.0.1"' "$TMP/latest-pin.json"
grep -q '"estado": "obsoleto"' "$TMP/latest-pin.json"
CHASEOS_MANIFIESTO="$TMP/manifiesto-pin.env" sh "$ROOT/scripts/generar-latest.sh" --check "$TMP/latest-pin.json" >/dev/null
# Version invalida: falla y no toca manifiesto ni latest.
cp "$TMP/manifiesto-pin.env" "$TMP/manifiesto-pin.antes"
cp "$TMP/latest-pin.json" "$TMP/latest-pin.antes"
if CHASEOS_MANIFIESTO="$TMP/manifiesto-pin.env" CHASEOS_LATEST_SALIDA="$TMP/latest-pin.json" \
  sh "$ROOT/scripts/pin-chase.sh" no-es-version >/dev/null 2>&1; then
  echo "pin-chase acepto una version invalida" >&2; exit 1
fi
cmp -s "$TMP/manifiesto-pin.env" "$TMP/manifiesto-pin.antes"
cmp -s "$TMP/latest-pin.json" "$TMP/latest-pin.antes"
grep -q 'pin-chase.sh' "$ROOT/docs/manifiesto-artefactos.md"
grep -q 'pin-chase.sh' "$ROOT/docs/manifiesto-artefactos.en.md"
echo "pin-chase atomico tests ok"
# Tarjeta USB e issue etapa4 como docs ES/EN enlazados.
grep -q 'F12' "$ROOT/docs/tarjeta-usb.md"
grep -q 'F12' "$ROOT/docs/usb-card.en.md"
grep -q 'tarjeta-usb.md' "$ROOT/README.md"
grep -q 'usb-card.en.md' "$ROOT/README.en.md"
grep -q 'compuerta' "$ROOT/docs/kernel-rust-etapa4.md"
grep -q 'gate' "$ROOT/docs/kernel-rust-stage4.en.md"
grep -q 'kernel-rust-etapa4.md' "$ROOT/README.md"

# Adopcion ChaseUSB: solo UUID en medio removible, nunca interno.
mkdir -p "$TMP/media-usb" "$TMP/media-interno" "$TMP/ram2"
printf '%s aaaa-1111 usb ext4\n%s bbbb-2222 interno ext4\n' \
  "$TMP/media-usb" "$TMP/media-interno" > "$TMP/media.txt"
printf '/dev/null - - ext4\n' > "$TMP/blkid-vacio.txt"
# Sin carpeta previa: se crea solo en el removible, con manifiesto UUID.
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid-vacio.txt" CHASE_USB_MEDIA_FILE="$TMP/media.txt" \
  CHASE_USB_RAM_DIR="$TMP/ram2" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>"$TMP/init.err")
printf '%s\n' "$out" | grep -q "^DATA=$TMP/media-usb/ChaseUSB\$"
printf '%s\n' "$out" | grep -q '^UUID=aaaa-1111$'
printf '%s\n' "$out" | grep -q '^ORIGEN=carpeta-creada$'
[ ! -e "$TMP/media-interno/ChaseUSB" ]
[ ! -e "$TMP/media-usb/ChaseUSB" ]
grep -q 'NO esta cifrada' "$TMP/init.err"
# Solo medio interno: no crea nada, RAM declarada.
printf '%s bbbb-2222 interno ext4\n' "$TMP/media-interno" > "$TMP/media-interno.txt"
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid-vacio.txt" CHASE_USB_MEDIA_FILE="$TMP/media-interno.txt" \
  CHASE_USB_RAM_DIR="$TMP/ram2" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>/dev/null)
printf '%s\n' "$out" | grep -q "^DATA=$TMP/ram2\$"
[ ! -e "$TMP/media-interno/ChaseUSB" ]
# Carpeta clonada a otro UUID: rechazo a RAM.
mkdir -p "$TMP/media-usb/ChaseUSB/config" "$TMP/media-usb/ChaseUSB/cerebro"
printf 'x\n' > "$TMP/media-usb/ChaseUSB/chase-portable.txt"
printf 'FORMATO=1\nCHASEDATA_UUID=otro-uuid\n' > "$TMP/media-usb/ChaseUSB/chaseos-manifiesto.env"
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid-vacio.txt" CHASE_USB_MEDIA_FILE="$TMP/media.txt" \
  CHASE_USB_RAM_DIR="$TMP/ram2" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>/dev/null)
printf '%s\n' "$out" | grep -q "^DATA=$TMP/ram2\$"
# Carpeta verificada por UUID: adopta.
printf 'FORMATO=1\nCHASEDATA_UUID=aaaa-1111\n' > "$TMP/media-usb/ChaseUSB/chaseos-manifiesto.env"
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid-vacio.txt" CHASE_USB_MEDIA_FILE="$TMP/media.txt" \
  CHASE_USB_RAM_DIR="$TMP/ram2" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>/dev/null)
printf '%s\n' "$out" | grep -q "^DATA=$TMP/media-usb/ChaseUSB\$"
printf '%s\n' "$out" | grep -q '^MANIFIESTO=verificado$'
# CHASEDATA en disco interno sin nombrar UUID: no se adopta.
mkdir -p "$TMP/p-interna/config" "$TMP/p-interna/cerebro"
printf '%s cccc-3333 CHASEDATA ext4 interno\n' "$TMP/p-interna" > "$TMP/blkid-interna.txt"
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid-interna.txt" CHASE_USB_MEDIA_FILE="$TMP/media-interno.txt" \
  CHASE_USB_RAM_DIR="$TMP/ram2" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>/dev/null)
printf '%s\n' "$out" | grep -q "^DATA=$TMP/ram2\$"

# LUKS opcional: abre con comando inyectado, verifica interior y
# declara cifrada en la primera pantalla; cryptsetup fijado en base.
grep -q '^main cryptsetup-' "$ROOT/scripts/base-packages.txt"
grep -q 'base-packages.txt' "$ROOT/scripts/build-iso.sh"
mkdir -p "$TMP/luks-interior/config" "$TMP/luks-interior/cerebro"
printf 'X=1\n' > "$TMP/luks-interior/config/chase.env"
printf 'FORMATO=1\nCHASEDATA_UUID=inner-uuid\n' > "$TMP/luks-interior/chaseos-manifiesto.env"
cat > "$TMP/fake-luks-open" <<EOF
#!/bin/sh
printf '%s\n' "$TMP/luks-interior"
EOF
chmod +x "$TMP/fake-luks-open"
printf '%s luks-uuid - crypto_LUKS usb\n' "$TMP/luks-dev" > "$TMP/blkid-luks.txt"
mkdir -p "$TMP/luks-dev"
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid-luks.txt" CHASE_USB_LUKS_OPEN_CMD="$TMP/fake-luks-open" \
  CHASE_USB_LUKS_INNER_UUID=inner-uuid CHASE_USB_RAM_DIR="$TMP/ram2" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>"$TMP/init.err")
printf '%s\n' "$out" | grep -q "^DATA=$TMP/luks-interior\$"
printf '%s\n' "$out" | grep -q '^CIFRADA=1$'
grep -q 'cifrada con LUKS' "$TMP/init.err"

# fsync/sync + ultima buena + verificacion de arranque + cierre limpio.
mkdir -p "$TMP/data2/config" "$TMP/data2/cerebro"
printf 'X=1\n' > "$TMP/data2/config/chase.env"
printf 'nota buena\n' > "$TMP/data2/cerebro/nota.md"
printf '#!/bin/sh\nprintf "sync %%s\\n" "$*" >> "%s/sync.log"\n' "$TMP" > "$TMP/fake-sync"
chmod +x "$TMP/fake-sync"
: > "$TMP/sync.log"
CHASE_USB_DATA="$TMP/data2" CHASE_BIN="$TMP/fake-chase" CHASE_USB_SYNC_BIN="$TMP/fake-sync" \
  CHASEOS_DATA_FILE="$TMP/chaseos-data.env" \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat >/dev/null 2>"$TMP/init.err"
grep -q 'sync ' "$TMP/sync.log"
[ -f "$TMP/data2/.ultima-buena/cerebro/nota.md" ]
grep -q 'cerebro/nota.md' "$TMP/data2/.ultima-buena/SHA256SUMS.txt"
grep -q '^LIMPIO=si$' "$TMP/data2/.chaseos-estado.env"
grep -q "^DATA=$TMP/data2\$" "$TMP/chaseos-data.env"
grep -q 'NO esta cifrada' "$TMP/init.err"
# Cierre sucio: no pisa la ultima buena y lo declara.
printf 'LIMPIO=no\n' > "$TMP/data2/.chaseos-estado.env"
printf 'nota cambiada tras corte\n' > "$TMP/data2/cerebro/nota.md"
CHASE_USB_DATA="$TMP/data2" CHASE_BIN="$TMP/fake-chase" CHASE_USB_SYNC_BIN="$TMP/fake-sync" \
  CHASEOS_DATA_FILE="$TMP/chaseos-data.env" \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat >/dev/null 2>"$TMP/init.err"
grep -q 'no cerro limpio' "$TMP/init.err"
grep -q 'nota buena' "$TMP/data2/.ultima-buena/cerebro/nota.md"

# Sync al reconectar: hook declarado + ruta = corre una vez con
# candado y registro; sin ruta o sin hook no corre nada solo.
sh -n "$ROOT/rootfs/usr/local/bin/chase-sync-reconectar" "$ROOT/rootfs/etc/network/if-up.d/chase-sync"
grep -q 'chase-sync-reconectar' "$ROOT/rootfs/etc/network/if-up.d/chase-sync"
printf 'default via 192.168.1.1 dev eth0\n' > "$TMP/ruta.txt"
printf '#!/bin/sh\nprintf "hook %%s %%s\\n" "$CHASE_SYNC_MOTIVO" "$CHASE_USB_DATA" >> "%s/hook.log"\n' "$TMP" \
  > "$TMP/data2/config/chase-sync-hook"
chmod +x "$TMP/data2/config/chase-sync-hook"
: > "$TMP/hook.log"
CHASE_USB_DATA="$TMP/data2" CHASE_SYNC_ROUTE_FILE="$TMP/ruta.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-sync-reconectar" reconexion >/dev/null
grep -q "^hook reconexion $TMP/data2\$" "$TMP/hook.log"
grep -q 'ok motivo=reconexion' "$TMP/data2/config/chase-sync.log"
printf 'sin ruta\n' > "$TMP/ruta.txt"
CHASE_USB_DATA="$TMP/data2" CHASE_SYNC_ROUTE_FILE="$TMP/ruta.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-sync-reconectar" reconexion >/dev/null 2>&1
[ "$(grep -c '^hook ' "$TMP/hook.log")" = 1 ]
grep -q 'sin-ruta' "$TMP/data2/config/chase-sync.log"
rm "$TMP/data2/config/chase-sync-hook"
printf 'default via 192.168.1.1 dev eth0\n' > "$TMP/ruta.txt"
CHASE_USB_DATA="$TMP/data2" CHASE_SYNC_ROUTE_FILE="$TMP/ruta.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-sync-reconectar" reconexion >/dev/null 2>&1
grep -q 'sin-hook' "$TMP/data2/config/chase-sync.log"
# El enganche viaja ejecutable en el overlay.
sh "$ROOT/scripts/build-overlay.sh" "$TMP/fake-chase" "$TMP/chaseusb.apkovl.tar.gz" >/dev/null
tar -tvzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q 'rwxr-xr-x.*./usr/local/bin/chase-sync-reconectar$'
tar -tvzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q 'rwxr-xr-x.*./etc/network/if-up.d/chase-sync$'
echo "revision zip chaseos tests ok"
# Un LUKS interno ajeno no bloquea la carpeta USB verificada.
printf '%s luks-interno - crypto_LUKS interno\n' "$TMP/luks-dev" > "$TMP/blkid-luks-interno.txt"
out=$(CHASE_USB_BLKID_FILE="$TMP/blkid-luks-interno.txt" CHASE_USB_MEDIA_FILE="$TMP/media.txt" \
  CHASE_USB_RAM_DIR="$TMP/ram2" CHASE_USB_DRY_RUN=1 \
  "$ROOT/rootfs/usr/local/bin/chase-usb-init" chat 2>/dev/null)
printf '%s\n' "$out" | grep -q "^DATA=$TMP/media-usb/ChaseUSB\$"
echo "luks interno no bloquea tests ok"

# M-375: la consola nunca reinicia sola en bucle; espera decision.
if grep -q 'Reiniciando en 5 segundos' "$ROOT/rootfs/usr/local/bin/chase-usb-console"; then
  echo "chase-usb-console volvio al bucle de reinicio automatico" >&2; exit 1; fi
grep -q 'No se va a reiniciar solo' "$ROOT/rootfs/usr/local/bin/chase-usb-console"
grep -q 'chase-asistente' "$ROOT/rootfs/usr/local/bin/chase-usb-init"
grep -q 'fondo-chaseos.jpg' "$ROOT/rootfs-desktop/etc/xdg/openbox/autostart"
grep -q 'bienvenida.html' "$ROOT/rootfs-desktop/etc/xdg/openbox/autostart"
[ -f "$ROOT/rootfs-desktop/usr/share/chaseos/fondo-chaseos.jpg" ]
[ -f "$ROOT/rootfs-desktop/usr/share/applications/chase-archivos.desktop" ]
echo "m375 sin bucle + escritorio Chase tests ok"

# Auditoria: validar latest.json como JSON estricto y verificar que el
# SHA-256 publicado en manifiesto.env aparezca en site/index.html.
M_DESK_SHA=$(awk -F= '$1 == "ISO_DESKTOP_SHA256" {print $2; exit}' "$ROOT/manifiesto.env")
test -n "$M_DESK_SHA"
if command -v python3 >/dev/null 2>&1; then
  python3 -c 'import json,sys; d=json.load(open(sys.argv[1], encoding="utf-8")); assert d["iso"]["desktop"]["sha256"] == sys.argv[2]' \
    "$ROOT/site/latest.json" "$M_DESK_SHA"
  echo "latest.json JSON estricto ok"
fi
grep -q "$M_DESK_SHA" "$ROOT/site/index.html"
echo "site/index.html SHA-256 sincronizado con manifiesto ok"
