#!/bin/sh
# generar-latest.sh - Genera site/latest.json, la unica version publica
# que la pagina de descargas lee, SOLO desde manifiesto.env (fuente
# unica). Nadie edita latest.json a mano ni escribe la version en la
# pagina/docs: CI corre --check y falla si el archivo generado difiere
# del guardado o si pagina/docs nombran otra version (tests).
#
# Uso:
#   scripts/generar-latest.sh [salida]     (defecto: site/latest.json)
#   scripts/generar-latest.sh --check [archivo]
# Variables de tren de release (release-iso.yml): CHASEOS_ISO_DESKTOP_
# SHA256/BYTES y CHASEOS_ISO_TERMINAL_SHA256/BYTES pisan los del
# manifiesto con los artefactos recien construidos, para publicar el
# latest.json de la release junto a las ISO. El manifiesto del repo se
# actualiza despues con esos mismos valores y latest.json se regenera.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
MANIFIESTO=${CHASEOS_MANIFIESTO:-$ROOT/manifiesto.env}
MODO=generar
SALIDA=$ROOT/site/latest.json
if [ "${1:-}" = "--check" ]; then MODO=check; SALIDA=${2:-$SALIDA}
elif [ -n "${1:-}" ]; then SALIDA=$1; fi

die() { echo "ERROR: $*" >&2; exit 1; }
[ -f "$MANIFIESTO" ] || die "falta el manifiesto $MANIFIESTO; sin fuente unica no genero latest.json"

# Parseo clave=valor, nunca se ejecuta el manifiesto como shell.
get() {
  awk -F= -v k="$1" '$1 == k {sub(/^[^=]*=/, ""); gsub(/[ \r]/, ""); print; exit}' "$MANIFIESTO"
}
CHASE_VERSION=$(get CHASE_VERSION)
ALPINE_VERSION=$(get ALPINE_VERSION)
ISO_VERSION=$(get ISO_PUBLICADA_CHASE_VERSION)
FECHA=$(get MANIFIESTO_FECHA)
CADUCA=$(get MANIFIESTO_CADUCA)
DESK_SHA=${CHASEOS_ISO_DESKTOP_SHA256:-$(get ISO_DESKTOP_SHA256)}
DESK_BYTES=${CHASEOS_ISO_DESKTOP_BYTES:-$(get ISO_DESKTOP_BYTES)}
TERM_SHA=${CHASEOS_ISO_TERMINAL_SHA256:-$(get ISO_TERMINAL_SHA256)}
TERM_BYTES=${CHASEOS_ISO_TERMINAL_BYTES:-$(get ISO_TERMINAL_BYTES)}
APK_VERSION=$(get CHASE_APK_VERSION)
# Identidad exacta de la release ISO (M-386): tag y archivo reales, para
# releases como v0.54-debian cuyo archivo no es chaseos-<version>-x86_64.iso.
# Sin estos campos se conserva el comportamiento historico Alpine.
ISO_TAG=$(get ISO_TAG)
DESK_ARCHIVO=$(get ISO_DESKTOP_ARCHIVO)
TERM_ARCHIVO=$(get ISO_TERMINAL_ARCHIVO)
ISO_SISTEMA=$(get ISO_SISTEMA)
[ -n "$ISO_SISTEMA" ] || ISO_SISTEMA=$(get BASE_SISTEMA)
[ -n "$ISO_TAG" ] || ISO_TAG="v$ISO_VERSION"
[ -n "$DESK_ARCHIVO" ] || DESK_ARCHIVO="chaseos-${ISO_VERSION}-x86_64.iso"
[ -n "$TERM_ARCHIVO" ] || TERM_ARCHIVO="chaseos-${ISO_VERSION}-terminal-x86_64.iso"
[ -n "$ISO_SISTEMA" ] || ISO_SISTEMA="Alpine"
printf '%s' "$ISO_TAG" | grep -Eq '^v[0-9A-Za-z][0-9A-Za-z._-]*$' || die "ISO_TAG invalido en manifiesto: '$ISO_TAG'"
printf '%s' "$DESK_ARCHIVO" | grep -Eq '^[0-9A-Za-z][0-9A-Za-z._-]*\.iso$' || die "ISO_DESKTOP_ARCHIVO invalido: '$DESK_ARCHIVO'"
printf '%s' "$ISO_SISTEMA" | grep -Eq '^[0-9A-Za-z][0-9A-Za-z._-]*$' || die "ISO_SISTEMA invalido: '$ISO_SISTEMA'"
if [ "$TERM_ARCHIVO" != "ninguno" ]; then
  printf '%s' "$TERM_ARCHIVO" | grep -Eq '^[0-9A-Za-z][0-9A-Za-z._-]*\.iso$' || die "ISO_TERMINAL_ARCHIVO invalido: '$TERM_ARCHIVO'"
fi

# Todo lo que entra al JSON se valida forma: sin comillas ni escapes
# que inyectar, la salida es determinista byte a byte.
semver() { printf '%s' "$1" | grep -Eq '^[0-9]+\.[0-9]+(\.[0-9]+)?$'; }
sha256ok() { printf '%s' "$1" | grep -Eq '^[0-9a-f]{64}$'; }
entero() { printf '%s' "$1" | grep -Eq '^[0-9]+$'; }
fechaok() { printf '%s' "$1" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'; }
semver "$CHASE_VERSION" || die "CHASE_VERSION invalida en manifiesto: '$CHASE_VERSION'"
semver "$ISO_VERSION" || die "ISO_PUBLICADA_CHASE_VERSION invalida: '$ISO_VERSION'"
semver "$APK_VERSION" || die "CHASE_APK_VERSION invalida: '$APK_VERSION'"
printf '%s' "$ALPINE_VERSION" | grep -Eq '^[0-9]+\.[0-9]+(\.[0-9]+)?$' || die "ALPINE_VERSION invalida: '$ALPINE_VERSION'"
fechaok "$FECHA" || die "MANIFIESTO_FECHA invalida: '$FECHA'"
fechaok "$CADUCA" || die "MANIFIESTO_CADUCA invalida: '$CADUCA'"
[ "$CADUCA" \> "$FECHA" ] || die "MANIFIESTO_CADUCA ($CADUCA) no es posterior a MANIFIESTO_FECHA ($FECHA)"
sha256ok "$DESK_SHA" || die "ISO_DESKTOP_SHA256 invalido o ausente en manifiesto"
entero "$DESK_BYTES" || die "ISO_DESKTOP_BYTES invalido o ausente en manifiesto"
if [ "$TERM_ARCHIVO" != "ninguno" ]; then
  sha256ok "$TERM_SHA" || die "ISO_TERMINAL_SHA256 invalido o ausente en manifiesto"
  entero "$TERM_BYTES" || die "ISO_TERMINAL_BYTES invalido o ausente en manifiesto"
fi

# Estado honesto: vigente solo si la ISO publicada trae el Chase fijado.
if [ "$ISO_VERSION" = "$CHASE_VERSION" ]; then ESTADO=vigente; else ESTADO=obsoleto; fi
DESK_FILE="$DESK_ARCHIVO"
TERM_FILE="$TERM_ARCHIVO"
ISO_BASE="https://github.com/iglm/chase-os/releases/download/${ISO_TAG}"
# Bloque terminal: objeto si la release trae esa ISO, null declarado si
# la release vigente (Debian) no la trae. Nunca se inventa un enlace.
if [ "$TERM_ARCHIVO" = "ninguno" ]; then
  TERM_JSON="null"
else
  TERM_JSON=$(printf '{\n      "archivo": "%s",\n      "url": "%s/%s",\n      "sha256": "%s",\n      "bytes": %s,\n      "sha256_url": "%s/%s.sha256"\n    }' "$TERM_FILE" "$ISO_BASE" "$TERM_FILE" "$TERM_SHA" "$TERM_BYTES" "$ISO_BASE" "$TERM_FILE")
fi

emitir() {
  cat <<EOF
{
  "generado_desde": "manifiesto.env",
  "generador": "scripts/generar-latest.sh",
  "version": "$ISO_VERSION",
  "chase_version": "$CHASE_VERSION",
  "chaseos_iso_version": "$ISO_VERSION",
  "alpine_version": "$ALPINE_VERSION",
  "estado": "$ESTADO",
  "manifiesto_fecha": "$FECHA",
  "manifiesto_caduca": "$CADUCA",
  "chase_release_url": "https://github.com/iglm/chase/releases/tag/v$CHASE_VERSION",
  "chaseos_release_url": "https://github.com/iglm/chase-os/releases/tag/$ISO_TAG",
  "chaseos_tag": "$ISO_TAG",
  "chase_agente_version": "$APK_VERSION",
  "iso_sistema": "$ISO_SISTEMA",
  "iso": {
    "desktop": {
      "archivo": "$DESK_FILE",
      "url": "$ISO_BASE/$DESK_FILE",
      "sha256": "$DESK_SHA",
      "bytes": $DESK_BYTES,
      "sha256_url": "$ISO_BASE/$DESK_FILE.sha256"
    },
    "terminal": $TERM_JSON,
    "secureboot_asset": false,
    "secureboot_nota": "La ISO normal no va firmada; si el PC exige Secure Boot, la guia de la vitrina (Rufus, HP Esc+F10 y Esc+F9) explica desactivarlo. No viene asset firmado en esta release."
  },
  "apk": {
    "version": "$APK_VERSION",
    "url": "https://github.com/iglm/chase/releases/download/v$APK_VERSION/Chase.apk",
    "nota": "APK fijado a la version publicada de Chase en manifiesto.env; nunca se enlaza releases/latest/download/Chase.apk sin version."
  }
}
EOF
}

if [ "$MODO" = check ]; then
  [ -f "$SALIDA" ] || die "falta $SALIDA; generalo con scripts/generar-latest.sh"
  TMP=$(mktemp)
  trap 'rm -f "$TMP"' EXIT INT TERM
  emitir > "$TMP"
  if cmp -s "$TMP" "$SALIDA"; then
    echo "latest.json coherente con manifiesto.env ($SALIDA)"
    exit 0
  fi
  echo "ERROR: $SALIDA difiere de lo que genera manifiesto.env." >&2
  echo "Siguiente paso: corre scripts/generar-latest.sh y guarda el resultado; no edites latest.json a mano." >&2
  diff "$SALIDA" "$TMP" >&2 || true
  exit 1
fi

# Escritura atomica: un corte nunca deja un latest.json a medias.
mkdir -p "$(dirname -- "$SALIDA")"
PART="$SALIDA.part.$$"
emitir > "$PART"
mv "$PART" "$SALIDA"
echo "latest.json generado desde manifiesto.env: $SALIDA (version $ISO_VERSION, estado $ESTADO)"
