#!/bin/sh
# Build chaseusb.apkovl.tar.gz for Alpine diskless boot.
# Usage: build-usb-os-overlay.sh /path/to/chase-linux-amd64 [output]
set -eu
BIN=${1:?uso: build-overlay.sh /ruta/a/chase-linux-amd64 [salida]}
OUT=${2:-chaseusb.apkovl.tar.gz}
[ -f "$BIN" ] && [ -x "$BIN" ] || { echo "ERROR: el binario Chase no existe o no es ejecutable: $BIN" >&2; echo "Siguiente paso: compila o descarga Chase y pasa su ruta." >&2; exit 1; }
if [ -n "${CHASE_BIN_SHA256:-}" ]; then
  actual=$(sha256sum "$BIN" | awk '{print $1}')
  [ "$actual" = "$CHASE_BIN_SHA256" ] || { echo "ERROR: SHA-256 del binario no coincide: esperado $CHASE_BIN_SHA256, obtenido $actual" >&2; exit 1; }
fi
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT INT TERM
cp -a "$ROOT/rootfs/." "$STAGE/"
mkdir -p "$STAGE/usr/local/bin" "$STAGE/usr/local/share/chase" "$STAGE/usr/local/share/chaseos"
# Manifiesto de versiones dentro del overlay (fecha y caducidad).
[ -f "$ROOT/manifiesto.env" ] && install -m 0644 "$ROOT/manifiesto.env" "$STAGE/usr/local/share/chaseos/manifiesto.env"
install -m 0755 "$BIN" "$STAGE/usr/local/bin/chase"
# TLS roots for model/API calls in a minimal Alpine rootfs, when available.
for ca in /etc/ssl/certs/ca-certificates.crt /etc/pki/tls/certs/ca-bundle.crt; do
  if [ -f "$ca" ]; then
    install -m 0644 "$ca" "$STAGE/usr/local/share/chase/ca-certificates.crt"
    break
  fi
done
find "$STAGE" -type d -exec chmod 0755 {} +
find "$STAGE" -type f -exec chmod 0644 {} +
chmod 0755 "$STAGE/usr/local/bin/chase" "$STAGE/usr/local/bin/chase-usb-init" "$STAGE/usr/local/bin/chase-usb-console" "$STAGE/usr/local/bin/chase-install" "$STAGE/usr/local/bin/chase-semaforo" "$STAGE/usr/local/bin/chase-asistente" "$STAGE/usr/local/bin/chase-sync-reconectar" "$STAGE/etc/local.d/chase-usb.start" "$STAGE/etc/network/if-up.d/chase-sync"
# Deterministic tar where GNU tar is available; plain tar fallback elsewhere.
# Escritura atomica + manifiesto SHA-256 al lado.
PART="$OUT.part.$$"
if tar --version >/dev/null 2>&1; then
  (cd "$STAGE" && tar --sort=name --owner=0 --group=0 --numeric-owner -cf - .) | gzip -n > "$PART"
else
  (cd "$STAGE" && tar -cf - .) | gzip -n > "$PART"
fi
mv "$PART" "$OUT"
hash=$(sha256sum "$OUT" | awk '{print $1}')
printf '%s  %s\n' "$hash" "$(basename "$OUT")" > "$OUT.sha256.part.$$"
mv "$OUT.sha256.part.$$" "$OUT.sha256"
printf '%s\nSHA-256: %s\n' "$OUT" "$hash"
