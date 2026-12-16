#!/bin/sh
# Boot the Rust kernel seed in QEMU/OVMF and require its serial marker.
# Usage: sh scripts/test-kernel-rust-qemu.sh [esp-dir]
# Needs: qemu-system-x86_64 and OVMF firmware (Debian/Ubuntu: qemu-system-x86 ovmf).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
ESP=${1:-"$ROOT/kernel-rust/esp"}
[ -f "$ESP/EFI/BOOT/BOOTX64.EFI" ] || sh "$ROOT/scripts/build-kernel-rust.sh" "$ESP"
command -v qemu-system-x86_64 >/dev/null 2>&1 || { echo "qemu-system-x86_64 not found" >&2; exit 1; }
CODE=""
for candidate in /usr/share/OVMF/OVMF_CODE_4M.fd /usr/share/OVMF/OVMF_CODE.fd \
                 /usr/share/ovmf/OVMF.fd /usr/share/qemu/OVMF.fd; do
  [ -f "$candidate" ] && CODE=$candidate && break
done
[ -n "$CODE" ] || { echo "OVMF firmware not found (install package: ovmf)" >&2; exit 1; }
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM
# Writable VARS copy when the split CODE/VARS layout is present.
FW_ARGS="-bios $CODE"
VARS_SRC=$(dirname "$CODE")/$(basename "$CODE" | sed 's/CODE/VARS/')
if [ -f "$VARS_SRC" ]; then
  cp "$VARS_SRC" "$TMP/OVMF_VARS.fd"
  FW_ARGS="-drive if=pflash,format=raw,readonly=on,file=$CODE -drive if=pflash,format=raw,file=$TMP/OVMF_VARS.fd"
fi
# The kernel parks the CPU after reporting; timeout ends QEMU on purpose.
# shellcheck disable=SC2086
timeout 20 qemu-system-x86_64 -machine q35 -m 256M $FW_ARGS \
  -drive file=fat:rw:"$ESP",format=raw,if=ide \
  -display none -serial file:"$TMP/serial.log" -monitor none || true
cat "$TMP/serial.log"
grep -q 'CHASEOS_RUST_BOOT_OK' "$TMP/serial.log" || {
  echo "FAIL: CHASEOS_RUST_BOOT_OK marker not seen on serial" >&2; exit 1; }
echo "kernel-rust qemu boot ok"
