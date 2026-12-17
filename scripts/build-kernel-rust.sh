#!/bin/sh
# Build the from-scratch Rust kernel seed and stage a UEFI ESP tree.
# Usage: sh scripts/build-kernel-rust.sh [output-dir]
# Output: <output-dir>/EFI/BOOT/BOOTX64.EFI (default: kernel-rust/esp)
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OUT=${1:-"$ROOT/kernel-rust/esp"}
command -v cargo >/dev/null 2>&1 || { echo "cargo not found: install Rust stable (rustup)" >&2; exit 1; }
if command -v rustup >/dev/null 2>&1; then
  rustup target list --installed | grep -q '^x86_64-unknown-uefi$' || \
    rustup target add x86_64-unknown-uefi
fi
cd "$ROOT/kernel-rust"
cargo build --release --locked --target x86_64-unknown-uefi
EFI="$ROOT/kernel-rust/target/x86_64-unknown-uefi/release/chaseos-kernel.efi"
[ -f "$EFI" ] || { echo "expected EFI binary missing: $EFI" >&2; exit 1; }
mkdir -p "$OUT/EFI/BOOT"
cp "$EFI" "$OUT/EFI/BOOT/BOOTX64.EFI"
echo "BOOTX64.EFI staged at $OUT/EFI/BOOT/BOOTX64.EFI ($(wc -c < "$OUT/EFI/BOOT/BOOTX64.EFI") bytes)"
