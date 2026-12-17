#!/bin/sh
# Pruebas del tramo 51-100 (ideas ChaseOS 71-80, 84, 90, 97).
# Corren en cualquier VM POSIX con mocks: sh tests/test-tramo-51-100.sh
set -eu
RAIZ=$(cd "$(dirname "$0")/.." && pwd)
BIN="$RAIZ/rootfs/usr/local/bin"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
ok=0; falla() { echo "FALLA: $1" >&2; exit 1; }
pasa() { ok=$((ok+1)); echo "ok $ok - $1"; }

# 71 audio: mock pipewire presente, config escrita
mkdir -p "$TMP/bin"; for b in pipewire wireplumber pw-top; do printf '#!/bin/sh\nexit 0\n' > "$TMP/bin/$b"; chmod +x "$TMP/bin/$b"; done
CHASE_BIN_DIR="$TMP/bin" "$BIN/chase-audio" estado | grep -q "pipewire: presente" || falla 71-estado
CHASE_AUDIO_CONF_DIR="$TMP/conf" "$BIN/chase-audio" preparar >/dev/null
grep -q quantum "$TMP/conf/10-chase-baja-latencia.conf" || falla 71-conf
pasa "71 pipewire estado+config"

# 72 transcripcion: sin binario declara B-WHISPER; con mock transcribe
echo "wav-falso" > "$TMP/a.wav"
CHASE_WHISPER_BIN="$TMP/no-existe" "$BIN/chase-transcribe" "$TMP/a.wav" 2>"$TMP/err" && falla 72-debio-fallar
grep -q B-WHISPER "$TMP/err" || falla 72-bloqueo-visible
printf '#!/bin/sh\necho "hola finca"\n' > "$TMP/whisper-cli"; chmod +x "$TMP/whisper-cli"
echo modelo > "$TMP/modelo.bin"
CHASE_WHISPER_BIN="$TMP/whisper-cli" CHASE_WHISPER_MODELO="$TMP/modelo.bin" \
  "$BIN/chase-transcribe" "$TMP/a.wav" | grep -q "hola finca" || falla 72-mock
pasa "72 transcripcion offline (bloqueo visible + mock)"

# 73 A/B: preparar toca solo inactiva, rollback vuelve
mkdir -p "$TMP/nuevo"; echo v2 > "$TMP/nuevo/version"
CHASE_AB_DIR="$TMP/ab" "$BIN/chase-ab" preparar "$TMP/nuevo" >/dev/null
CHASE_AB_DIR="$TMP/ab" "$BIN/chase-ab" estado | grep -q "activa=b" || falla 73-activa
[ "$(cat "$TMP/ab/b/version")" = v2 ] || falla 73-contenido
CHASE_AB_DIR="$TMP/ab" "$BIN/chase-ab" rollback >/dev/null
CHASE_AB_DIR="$TMP/ab" "$BIN/chase-ab" estado | grep -q "activa=a" || falla 73-rollback
pasa "73 A/B con rollback"

# 74 overlay: fabrica descarta no guardado, conserva guardado
mkdir -p "$TMP/ov/cambios"; echo x > "$TMP/ov/cambios/guardado.txt"
CHASE_OVERLAY_DIR="$TMP/ov" "$BIN/chase-overlay" guardar >/dev/null
echo y > "$TMP/ov/cambios/temporal.txt"
CHASE_OVERLAY_DIR="$TMP/ov" "$BIN/chase-overlay" fabrica >/dev/null
[ ! -e "$TMP/ov/cambios/temporal.txt" ] && [ -e "$TMP/ov/guardado/guardado.txt" ] || falla 74
pasa "74 overlay fabrica"

# 75 zram: 1 GiB RAM -> 512 MiB zram zstd; techo 2 GiB
"$BIN/chase-zram" 1048576 | grep -q "zram_bytes=536870912" || falla 75-1g
"$BIN/chase-zram" 16777216 | grep -q "zram_bytes=2147483648" || falla 75-techo
pasa "75 zram zstd dimensionada"

# 76 energia: perfil aplicado sobre sysfs mock
mkdir -p "$TMP/sys/devices/system/cpu/cpu0/cpufreq"
echo schedutil > "$TMP/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"
CHASE_SYSFS="$TMP/sys" "$BIN/chase-energia" ahorro | grep -q "cpus_ajustadas=1" || falla 76
[ "$(cat "$TMP/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor")" = powersave ] || falla 76-gov
pasa "76 perfiles de energia"

# 77 observabilidad: identifica el proceso culpable en lenguaje llano
printf '92.0 10.0 minero\n5.0 2.0 chase\n' > "$TMP/ps.txt"
"$BIN/chase-observa" "$TMP/ps.txt" | grep -q "minero" || falla 77
"$BIN/chase-observa" "$TMP/ps.txt" | grep -q "sospechoso" || falla 77-llano
pasa "77 observabilidad llana"

# 78 respaldo cifrado: crear, borrar, restaurar, hash identico
mkdir -p "$TMP/datos"; echo "cosecha 47" > "$TMP/datos/nota.txt"
CHASE_RESPALDO_CLAVE=clave-de-prueba "$BIN/chase-respaldo" crear "$TMP/datos" "$TMP/copia.enc" >/dev/null
grep -q "cosecha" "$TMP/copia.enc" && falla 78-texto-plano-en-copia
CHASE_RESPALDO_CLAVE=clave-de-prueba "$BIN/chase-respaldo" restaurar "$TMP/copia.enc" "$TMP/restaurado" | grep -q verificado || falla 78-restaurar
[ "$(cat "$TMP/restaurado/datos/nota.txt")" = "cosecha 47" ] || falla 78-contenido
pasa "78 respaldo cifrado verificado por hash"

# 79 verificacion de arranque: integro pasa, modificado alerta
mkdir -p "$TMP/boot"; echo kernel > "$TMP/boot/vmlinuz"; echo init > "$TMP/boot/initramfs"
"$BIN/chase-verifica-arranque" generar "$TMP/boot" "$TMP/manifiesto" >/dev/null
"$BIN/chase-verifica-arranque" verificar "$TMP/boot" "$TMP/manifiesto" | grep -q integro || falla 79-ok
echo alterado > "$TMP/boot/vmlinuz"
"$BIN/chase-verifica-arranque" verificar "$TMP/boot" "$TMP/manifiesto" 2>/dev/null && falla 79-debio-alertar
pasa "79 integridad de arranque"

# 80 compatibilidad: matriz con mocks
mkdir -p "$TMP/sys2/class/net/wlan0" "$TMP/sys2/class/sound/card0" "$TMP/sys2/power"
echo "mem disk" > "$TMP/sys2/power/state"
CHASE_SYSFS="$TMP/sys2" CHASE_BIN_DIR="$TMP/bin" "$BIN/chase-compatibilidad" > "$TMP/compat.txt"
grep -q "wifi: verificado" "$TMP/compat.txt" && grep -q "camara: no-soportado" "$TMP/compat.txt" || falla 80
pasa "80 compatibilidad de hardware"

# 84/90 auditoria unsafe + corpus fuzz
mkdir -p "$TMP/src"; printf 'fn a() { unsafe {} }\nfn b() {}\n' > "$TMP/src/main.rs"
sh "$RAIZ/scripts/auditar-unsafe.sh" "$TMP/src" | grep -q "total_unsafe=1" || falla 84
sh "$RAIZ/scripts/auditar-unsafe.sh" --fuzz-corpus "$TMP/corpus" >/dev/null
[ "$(ls "$TMP/corpus" | wc -l)" -eq 8 ] || falla 90-corpus
pasa "84/90 auditoria unsafe + corpus fuzz"

# 97 lite: dictamen segun RAM
"$BIN/chase-lite" 786432 | grep -q "Lite con zram" || falla 97
"$BIN/chase-lite" 262144 >/dev/null 2>&1 && falla 97-minimo
pasa "97 ChaseOS Lite"

echo "TODAS PASAN: $ok grupos"
