#!/bin/sh
# ChaseOS tramo 51-100 (2026-12-17). POSIX sh, sin dependencias nuevas.
set -eu
# Ideas 84/90: auditoria de unsafe del kernel Rust + corpus de fuzzing
# determinista para el parser de la shell del kernel.
# uso: auditar-unsafe.sh [dir-src]        -> conteo unsafe por archivo
#      auditar-unsafe.sh --fuzz-corpus <dir> -> genera entradas de prueba
if [ "${1:-}" = "--fuzz-corpus" ]; then
  DIR="${2:?uso: --fuzz-corpus <dir>}"; mkdir -p "$DIR"
  i=0
  for entrada in "ayuda" "asignador" "" "comando-inexistente" \
      "$(printf 'a%.0s' $(seq 1 500))" "AYUDA" "  ayuda  " "asignador extra"; do
    i=$((i+1)); printf '%s\n' "$entrada" > "$DIR/caso-$i.txt"
  done
  echo "corpus: $i casos en $DIR (correr contra la shell en QEMU: scripts/test-kernel-rust-qemu.sh)"
  exit 0
fi
SRC="${1:-kernel-rust/src}"
TOTAL=0
for f in "$SRC"/*.rs; do
  [ -f "$f" ] || continue
  n=$(grep -c 'unsafe' "$f" || true)
  echo "$f: $n lineas con unsafe"
  TOTAL=$((TOTAL+n))
done
echo "total_unsafe=$TOTAL"
echo "meta idea 84: unsafe solo tras el HAL tipado; hoy main.rs concentra el arranque UEFI"
