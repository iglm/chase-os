#!/bin/sh
# pin-chase.sh - Fija una version nueva de Chase para la proxima ISO
# SIN romper CI ni mentir sobre la ISO descargable.
#
# Uso:
#   scripts/pin-chase.sh <version> [fecha] [caduca]
#   scripts/pin-chase.sh 0.51.0
#   scripts/pin-chase.sh 0.51.0 2026-12-19 2026-12-26
#
# Por que existe (reparacion 2026-12-18): el commit "pin" editaba a
# mano CHASE_VERSION e ISO_PUBLICADA_CHASE_VERSION en manifiesto.env
# sin regenerar site/latest.json, asi que CI (generar-latest.sh
# --check) fallaba y GitHub mandaba correo de error en cada release,
# aunque minutos despues el commit "ISO publicada" lo arreglara.
# Peor: ISO_PUBLICADA subia antes de que la ISO existiera, con los
# SHA-256 de la ISO anterior.
#
# Este script hace el pin atomico y honesto en un solo paso:
#   1. Sube SOLO CHASE_VERSION (+ fecha/caducidad del manifiesto).
#   2. NO toca ISO_PUBLICADA_CHASE_VERSION ni los SHA/bytes: la ISO
#      descargable sigue siendo la anterior, declarada "obsoleto" en
#      latest.json hasta que release-iso la reconstruya y se actualice
#      el manifiesto con los artefactos reales.
#   3. Regenera site/latest.json desde el manifiesto y corre --check.
# Si algo falla, restaura manifiesto y latest.json como estaban.
# El commit del pin debe llevar manifiesto.env Y site/latest.json.
#
# Variables para tests: CHASEOS_MANIFIESTO y CHASEOS_LATEST_SALIDA
# pisan las rutas por defecto, igual que en generar-latest.sh.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
MANIFIESTO=${CHASEOS_MANIFIESTO:-$ROOT/manifiesto.env}
LATEST=${CHASEOS_LATEST_SALIDA:-$ROOT/site/latest.json}

die() { echo "ERROR: $*" >&2; exit 1; }

VERSION=${1:-}
[ -n "$VERSION" ] || die "uso: scripts/pin-chase.sh <version> [fecha] [caduca]"
printf '%s' "$VERSION" | grep -Eq '^[0-9]+\.[0-9]+(\.[0-9]+)?$' \
  || die "version invalida: '$VERSION' (esperado X.Y o X.Y.Z)"
FECHA=${2:-$(date +%F)}
printf '%s' "$FECHA" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' \
  || die "fecha invalida: '$FECHA' (esperado AAAA-MM-DD)"
CADUCA=${3:-}
if [ -z "$CADUCA" ]; then
  CADUCA=$(date -d "$FECHA +7 days" +%F 2>/dev/null) \
    || die "no pude calcular la caducidad; pasala explicita: pin-chase.sh $VERSION $FECHA <caduca>"
fi
printf '%s' "$CADUCA" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' \
  || die "caduca invalida: '$CADUCA' (esperado AAAA-MM-DD)"
[ "$CADUCA" \> "$FECHA" ] || die "caduca ($CADUCA) no es posterior a fecha ($FECHA)"
[ -f "$MANIFIESTO" ] || die "falta el manifiesto $MANIFIESTO"
for clave in CHASE_VERSION MANIFIESTO_FECHA MANIFIESTO_CADUCA ISO_PUBLICADA_CHASE_VERSION; do
  grep -q "^$clave=" "$MANIFIESTO" || die "manifiesto sin $clave; no fijo a ciegas"
done

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM
cp "$MANIFIESTO" "$TMP/manifiesto.orig"
[ -f "$LATEST" ] && cp "$LATEST" "$TMP/latest.orig" || : > "$TMP/latest.ausente"

restaurar() {
  cp "$TMP/manifiesto.orig" "$MANIFIESTO"
  if [ -f "$TMP/latest.ausente" ]; then rm -f "$LATEST";
  else cp "$TMP/latest.orig" "$LATEST"; fi
}

# Solo tres claves cambian; ISO_PUBLICADA y SHA/bytes quedan intactos.
awk -v v="$VERSION" -v f="$FECHA" -v c="$CADUCA" '
  /^CHASE_VERSION=/       { print "CHASE_VERSION=" v; next }
  /^MANIFIESTO_FECHA=/    { print "MANIFIESTO_FECHA=" f; next }
  /^MANIFIESTO_CADUCA=/   { print "MANIFIESTO_CADUCA=" c; next }
  { print }
' "$TMP/manifiesto.orig" > "$TMP/manifiesto.nuevo"
cp "$TMP/manifiesto.nuevo" "$MANIFIESTO"

if ! CHASEOS_MANIFIESTO="$MANIFIESTO" sh "$ROOT/scripts/generar-latest.sh" "$LATEST" >/dev/null; then
  restaurar
  die "generar-latest.sh fallo tras el pin; manifiesto y latest.json restaurados"
fi
if ! CHASEOS_MANIFIESTO="$MANIFIESTO" sh "$ROOT/scripts/generar-latest.sh" --check "$LATEST" >/dev/null; then
  restaurar
  die "latest.json no quedo coherente tras el pin; manifiesto y latest.json restaurados"
fi

ISO=$(awk -F= '$1 == "ISO_PUBLICADA_CHASE_VERSION" {print $2; exit}' "$MANIFIESTO")
echo "pin Chase $VERSION fijado ($FECHA, caduca $CADUCA); ISO publicada sigue $ISO (obsoleta hasta reconstruir); latest.json regenerado y coherente."
echo "Commit del pin: manifiesto.env + site/latest.json juntos, nunca uno solo."
