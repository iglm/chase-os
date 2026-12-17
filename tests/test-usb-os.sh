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
printf 'sda 500G disk\nsda2 400G part ntfs\n' > "$TMP/lsblk.txt"
printf '32' > "$TMP/free.txt"
CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk.txt" CHASE_INSTALL_FREE_FILE="$TMP/free.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-install" junto | grep -q 'LISTO PARA INSTALAR JUNTO A WINDOWS'
printf '0' > "$TMP/free.txt"
if CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk.txt" CHASE_INSTALL_FREE_FILE="$TMP/free.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-install" junto >/dev/null; then echo "junto sin espacio debio fallar" >&2; exit 1; fi
"$ROOT/rootfs/usr/local/bin/chase-install" probar | grep -q 'PROBAR SIN INSTALAR'
"$ROOT/rootfs/usr/local/bin/chase-install" todo | grep -q 'BORRA todo el disco'
if "$ROOT/rootfs/usr/local/bin/chase-install" ejecutar todo 2>/dev/null; then echo "ejecutar sin activacion debio bloquear" >&2; exit 1; fi
tar -tzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q './usr/local/bin/chase-install$'
echo "usb-os tests ok"

# --- Reparacion 2026-12-16 (orden de Lucas: tocar los OS) ---
# La ISO precarga la ultima release publicada, no 0.22.3, y verifica
# el tarball contra SHA256SUMS.txt de la release.
grep -q 'CHASE_VERSION=${CHASE_VERSION:-0.28.0}' "$ROOT/scripts/build-iso.sh"
grep -q 'SHA256SUMS.txt' "$ROOT/scripts/build-iso.sh"
grep -q "proto '=https'" "$ROOT/scripts/build-iso.sh"
if grep -q '0.22.3' "$ROOT/scripts/build-iso.sh"; then echo "version vieja en build-iso" >&2; exit 1; fi
# Overlay con manifiesto SHA-256 y chase-install ejecutable dentro.
[ -f "$TMP/chaseusb.apkovl.tar.gz.sha256" ]
(cd "$TMP" && sha256sum -c chaseusb.apkovl.tar.gz.sha256 >/dev/null)
tar -tvzf "$TMP/chaseusb.apkovl.tar.gz" | grep -q 'rwxr-xr-x.*./usr/local/bin/chase-install$'
# Plan exacto con guardas EFI/MSR/BitLocker/respaldo.
printf '32' > "$TMP/free.txt"
CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk.txt" CHASE_INSTALL_FREE_FILE="$TMP/free.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-install" junto | grep -q 'PLAN EXACTO'
CHASE_INSTALL_LSBLK_FILE="$TMP/lsblk.txt" CHASE_INSTALL_FREE_FILE="$TMP/free.txt" \
  "$ROOT/rootfs/usr/local/bin/chase-install" junto | grep -q 'BitLocker'
"$ROOT/rootfs/usr/local/bin/chase-install" todo | grep -q 'EFI y MSR'
# Config de secretos cerrada 0700 tras init.
[ "$(stat -c %a "$TMP/data/config")" = 700 ]
# Fallback RAM declarado en el propio init (sin parche awk obligatorio).
grep -q 'CHASE_LIVE_RAM_FALLBACK' "$ROOT/rootfs/usr/local/bin/chase-usb-init"
echo "reparacion chaseos tests ok"
# Etapa 2 Fase B: asistente y manifiesto presentes.
sh -n "$ROOT/rootfs/usr/local/bin/chase-asistente"
grep -q '7api' "$ROOT/rootfs/usr/local/bin/chase-asistente"
grep -q '0.28.0 exacto' "$ROOT/docs/manifiesto-artefactos.md"
echo "etapa2 faseb tests ok"
