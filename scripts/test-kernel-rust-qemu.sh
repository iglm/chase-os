#!/bin/sh
# Boot the Rust terminal OS in QEMU/OVMF and drive its shell over
# serial: wait for the terminal marker, send real commands, and
# require their real answers. This proves stage 2 is an interactive
# terminal, not just a boot banner.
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
QPID=""
CPID=""
cleanup() {
  [ -n "$QPID" ] && kill "$QPID" 2>/dev/null || true
  [ -n "$CPID" ] && kill "$CPID" 2>/dev/null || true
  rm -rf "$TMP"
}
trap cleanup EXIT INT TERM
# Writable VARS copy when the split CODE/VARS layout is present.
FW_ARGS="-bios $CODE"
VARS_SRC=$(dirname "$CODE")/$(basename "$CODE" | sed 's/CODE/VARS/')
if [ -f "$VARS_SRC" ]; then
  cp "$VARS_SRC" "$TMP/OVMF_VARS.fd"
  FW_ARGS="-drive if=pflash,format=raw,readonly=on,file=$CODE -drive if=pflash,format=raw,file=$TMP/OVMF_VARS.fd"
fi
# Serial as a pipe chardev: on Linux the FIFOs must exist before
# QEMU starts; it then opens $TMP/ser.in for reading and
# $TMP/ser.out for writing, so the test can type commands into
# the terminal and read the answers, like a human on a serial line.
mkfifo "$TMP/ser.in" "$TMP/ser.out"
# shellcheck disable=SC2086
qemu-system-x86_64 -machine q35 -m 256M $FW_ARGS \
  -drive file=fat:rw:"$ESP",format=raw,if=ide \
  -display none -monitor none \
  -chardev pipe,id=ser0,path="$TMP/ser" -serial chardev:ser0 &
QPID=$!
# Wait for QEMU to create the FIFOs, then drain output to a log.
i=0
while [ ! -p "$TMP/ser.out" ] && [ $i -lt 50 ]; do sleep 0.2; i=$((i+1)); done
[ -p "$TMP/ser.out" ] || { echo "FAIL: serial pipe not created" >&2; exit 1; }
cat "$TMP/ser.out" > "$TMP/serial.log" &
CPID=$!
# Wait (max ~30 s) for the shell prompt marker before typing, so no
# keystrokes are lost while the firmware is still booting.
i=0
while ! grep -q 'CHASEOS_RUST_TERMINAL_OK' "$TMP/serial.log" 2>/dev/null; do
  i=$((i+1))
  [ $i -lt 150 ] || { cat "$TMP/serial.log"; echo "FAIL: terminal marker not seen" >&2; exit 1; }
  sleep 0.2
done
# Type real commands, one line at a time, like a human would.
printf 'ayuda\r' > "$TMP/ser.in"
sleep 1
printf 'eco hola-chaseos-terminal\r' > "$TMP/ser.in"
sleep 1
printf 'memoria\r' > "$TMP/ser.in"
sleep 1
printf 'version\r' > "$TMP/ser.in"
sleep 1
printf 'asignador\r' > "$TMP/ser.in"
sleep 2
kill "$QPID" 2>/dev/null || true
QPID=""
sleep 0.5
cat "$TMP/serial.log"
for expected in 'CHASEOS_RUST_BOOT_OK' 'CHASEOS_RUST_TERMINAL_OK' 'chase> ' \
                'comandos:' 'hola-chaseos-terminal' 'usable RAM' \
                'sistema de mero terminal' 'CHASEOS_RUST_EXIT_BOOT_OK' \
                'patron verificado byte a byte: OK' 'sin firmware'; do
  grep -q "$expected" "$TMP/serial.log" || {
    echo "FAIL: expected answer not seen on serial: $expected" >&2; exit 1; }
done
echo "kernel-rust qemu terminal ok"
