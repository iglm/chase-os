#!/bin/sh
# Pruebas tramo ChaseOS+nativo (82,83,85,86,87,88,89,D33,D35,D61,D62,D84,D87)
# sh tests/run.sh   (mocks propios en tmp; ningun instalador se ejecuta)
set -eu
RAIZ=$(cd "$(dirname "$0")/.." && pwd); BIN="$RAIZ/bin"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
ok=0; falla() { echo "FALLA: $1" >&2; exit 1; }
pasa() { ok=$((ok+1)); echo "ok $ok - $1"; }

# 82 RT: plan calcula periodo 256/48000=5.33ms; xruns cuenta
"$BIN/chase-rt-audio" plan 256 48000 | grep -q "periodo_ns=5333333" || falla 82-plan
printf 'xrun detected\nok\nunderrun\n' > "$TMP/log"; "$BIN/chase-rt-audio" xruns "$TMP/log" | grep -q "xruns=2" || falla 82-xruns
pasa "82 plan SCHED_DEADLINE + conteo xruns"

# 83 afinidad: mock proc/sys, IRQ audio detectada, mascara cpu1=2
mkdir -p "$TMP/proc" "$TMP/sys/irq/24"
printf 'processor:0\nprocessor:1\n' > "$TMP/proc/cpuinfo"
printf ' 24: 100 0 snd_hda_intel\n 25: 5 0 eth0\n' > "$TMP/proc/interrupts"
echo "quiet" > "$TMP/proc/cmdline"; echo f > "$TMP/sys/irq/24/smp_affinity"
CHASE_PROC="$TMP/proc" CHASE_SYSFS="$TMP/sys" "$BIN/chase-afinidad" plan 1 > "$TMP/af.txt"
grep -q "mascara_affinity=2" "$TMP/af.txt" && grep -q "irq_audio=24" "$TMP/af.txt" && grep -q "isolcpus=1" "$TMP/af.txt" || falla 83-plan
pasa "83 afinidad plan con IRQ audio e isolcpus declarado"

# 83 jitter: p99 de 100 muestras (1..100 -> p99=99 no cumple; 1..40 cumple)
seq 1 100 > "$TMP/j1.txt"; "$BIN/chase-jitter" analizar "$TMP/j1.txt" | grep -q "p99_us=99" || falla 83-p99
seq 1 40 > "$TMP/j2.txt"; "$BIN/chase-jitter" analizar "$TMP/j2.txt" | grep -q "CUMPLE" || falla 83-cumple
printf 'T: 0 (1) P:80 I:1000 C:100 Min: 2 Act: 5 Avg: 4 Max: 37\n' > "$TMP/ct.txt"
"$BIN/chase-jitter" cyclictest "$TMP/ct.txt" | grep -q "max_global_us=37" || falla 83-cyclictest
pasa "83 jitter p99 + parseo cyclictest"

# 85 IOMMU: sin grupos declara B-IOMMU; con grupos+unidad declara activo
mkdir -p "$TMP/sys2/kernel/iommu_groups" "$TMP/sys2/class/iommu"
CHASE_SYSFS="$TMP/sys2" CHASE_PROC="$TMP/proc" "$BIN/chase-iommu" | grep -q "B-IOMMU" || falla 85-vacio
mkdir -p "$TMP/sys2/kernel/iommu_groups/0" "$TMP/sys2/class/iommu/iommu0"
CHASE_SYSFS="$TMP/sys2" CHASE_PROC="$TMP/proc" "$BIN/chase-iommu" | grep -q "IOMMU activo" || falla 85-activo
pasa "85 chequeo IOMMU honesto en ambos sentidos"

# 86 drivers: tarjeta USB + bluetooth inventariados
mkdir -p "$TMP/sys3/class/sound" "$TMP/sys3/class/bluetooth/hci0" "$TMP/devices/usb1" "$TMP/proc3/asound"
ln -s "$TMP/devices/usb1" "$TMP/sys3/class/sound/card0.tmp" 2>/dev/null || true
mkdir -p "$TMP/sys3/class/sound/card0"; echo USBMic > "$TMP/sys3/class/sound/card0/id"
ln -s "$TMP/devices/usb1" "$TMP/sys3/class/sound/card0/device"
printf ' 0 [USBMic]: USB-Audio\n' > "$TMP/proc3/asound/cards"
CHASE_SYSFS="$TMP/sys3" CHASE_PROC="$TMP/proc3" "$BIN/chase-drivers-audio" > "$TMP/dr.txt"
grep -q "clase=USB Audio" "$TMP/dr.txt" && grep -q "bluetooth=hci0" "$TMP/dr.txt" || falla 86
pasa "86 inventario drivers USB/Bluetooth"

# 87 DSP: fallback CPU satura; equivalencia con mock propio identico
printf '10000\n20000\n-20000\n' > "$TMP/m.txt"
CHASE_SYSFS="$TMP/vacio" CHASE_DEV="$TMP/vacio" "$BIN/chase-dsp" procesar "$TMP/m.txt" 2 2>/dev/null | grep -qx 32767 || falla 87-satura
cat > "$TMP/dsp-mock.sh" <<'EOF'
#!/bin/sh
awk -v g="$1" '{v=int($1*g); if(v>32767)v=32767; if(v<-32768)v=-32768; print v}'
EOF
chmod +x "$TMP/dsp-mock.sh"
CHASE_DSP_CMD="$TMP/dsp-mock.sh" "$BIN/chase-dsp" equivalencia "$TMP/m.txt" 2 | grep -q identica || falla 87-equiv
CHASE_SYSFS="$TMP/vacio" CHASE_DEV="$TMP/vacio" "$BIN/chase-dsp" estado | grep -q "ruta_activa=cpu" || falla 87-estado
pasa "87 fallback CPU + equivalencia DSP"

# 88 DVFS: estado sin cpufreq declara; aplicar sobre mock escribe governor+PM
mkdir -p "$TMP/sys4/devices/system/cpu/cpu0/cpufreq" "$TMP/sys4/class/sound/card0/device/power" "$TMP/sys4/power"
echo schedutil > "$TMP/sys4/devices/system/cpu/cpu0/cpufreq/scaling_governor"
echo "schedutil powersave performance" > "$TMP/sys4/devices/system/cpu/cpu0/cpufreq/scaling_available_governors"
echo on > "$TMP/sys4/class/sound/card0/device/power/control"; echo "mem freeze" > "$TMP/sys4/power/state"
CHASE_SYSFS="$TMP/sys4" "$BIN/chase-dvfs" estado | grep -q "wake-on-voice: B-HARDWARE" || falla 88-wake
CHASE_SYSFS="$TMP/sys4" "$BIN/chase-dvfs" aplicar ahorro | grep -q "cpus_ajustadas=1" || falla 88-aplicar
[ "$(cat "$TMP/sys4/devices/system/cpu/cpu0/cpufreq/scaling_governor")" = powersave ] || falla 88-gov
[ "$(cat "$TMP/sys4/class/sound/card0/device/power/control")" = auto ] || falla 88-pm
pasa "88 DVFS + runtime PM + wake-on-voice declarado"

# 89 hotplug/firmware: corrupto rechazado, bueno entra, rollback vuelve, diff
mkdir -p "$TMP/sys5/class/sound/card0" "$TMP/sys5/class/net/eth0"
CHASE_SYSFS="$TMP/sys5" "$BIN/chase-hotplug" foto "$TMP/foto.txt" >/dev/null
mkdir -p "$TMP/sys5/class/sound/card1"
CHASE_SYSFS="$TMP/sys5" "$BIN/chase-hotplug" comparar "$TMP/foto.txt" | grep -q "+ sound/card1" || falla 89-diff
echo fw-v1 > "$TMP/fw1.bin"; echo fw-v2 > "$TMP/fw2.bin"
s1=$(sha256sum "$TMP/fw1.bin" | awk '{print $1}'); s2=$(sha256sum "$TMP/fw2.bin" | awk '{print $1}')
"$BIN/chase-hotplug" firmware-preparar "$TMP/slots" "$TMP/fw1.bin" "$s1" >/dev/null
"$BIN/chase-hotplug" firmware-preparar "$TMP/slots" "$TMP/fw2.bin" "0000malo" 2>/dev/null && falla 89-corrupto-aceptado
"$BIN/chase-hotplug" firmware-preparar "$TMP/slots" "$TMP/fw2.bin" "$s2" | grep -q "ranura_activa=a" || falla 89-v2
"$BIN/chase-hotplug" firmware-rollback "$TMP/slots" | grep -q "ranura_activa=b" || falla 89-rollback
pasa "89 hotplug diff + firmware SHA-256 + rollback A/B"

# D33 terminal: lectura pasa, destructivo bloqueado, confirmacion ligada
export CHASE_TERMINAL_LOG="$TMP/terminal.log"; mkdir -p "$TMP/carpeta"; echo hola > "$TMP/carpeta/nota.txt"
"$BIN/chase-terminal-segura" clasificar "ls -la" | grep -qx lectura || falla D33-lectura
"$BIN/chase-terminal-segura" clasificar "rm -rf /" | grep -q riesgoso || falla D33-rm
"$BIN/chase-terminal-segura" ejecutar "cat nota.txt" "$TMP/carpeta" 2>/dev/null | grep -qx hola || falla D33-ejecuta
"$BIN/chase-terminal-segura" ejecutar "rm nota.txt" "$TMP/carpeta" 2>/dev/null && falla D33-no-bloqueo
[ -f "$TMP/carpeta/nota.txt" ] || falla D33-borro-sin-confirmar
cod=$("$BIN/chase-terminal-segura" confirmar "rm nota.txt" "$TMP/carpeta" | sed -n 's/codigo_confirmacion=\([a-f0-9]*\).*/\1/p')
"$BIN/chase-terminal-segura" ejecutar-confirmado "rm nota.txt" "codigo-malo" "$TMP/carpeta" 2>/dev/null && falla D33-codigo-malo
"$BIN/chase-terminal-segura" ejecutar-confirmado "rm nota.txt" "$cod" "$TMP/carpeta" 2>/dev/null
[ ! -f "$TMP/carpeta/nota.txt" ] && grep -q bloqueado "$TMP/terminal.log" || falla D33-confirmado
pasa "D33 terminal solo-lectura + confirmacion ligada + historial"

# D35 accesibilidad: plan valido pasa, clic sin punto y sin verificacion fallan
printf 'hoja\taccesibilidad\tcelda A1\tvalor leido\neditor\tatajo\tCtrl+S\ttitulo sin asterisco\n' > "$TMP/plan.tsv"
"$BIN/chase-accesibilidad" validar-plan "$TMP/plan.tsv" | grep -q plan_valido || falla D35-valido
printf 'navegador\tclic\tboton\t\n' > "$TMP/plan-malo.tsv"
"$BIN/chase-accesibilidad" validar-plan "$TMP/plan-malo.tsv" >/dev/null 2>&1 && falla D35-malo-paso
env -u DISPLAY -u WAYLAND_DISPLAY "$BIN/chase-accesibilidad" estado | grep -q "B-SESION" || falla D35-estado
pasa "D35 plan accesibilidad validado + sesion declarada"

# D61 dictado: STT mock + vocabulario propio
cat > "$TMP/stt-mock.sh" <<'EOF'
#!/bin/sh
cat >/dev/null; echo "revisar la roya del lote tres"
EOF
chmod +x "$TMP/stt-mock.sh"; printf 'lote tres\tlote 3\n' > "$TMP/vocab.tsv"; echo audio > "$TMP/a.wav"
CHASE_STT_CMD="$TMP/stt-mock.sh" "$BIN/chase-dictado" "$TMP/a.wav" "$TMP/vocab.tsv" | grep -qx "revisar la roya del lote 3" || falla D61
pasa "D61 dictado con correccion de vocabulario"

# D62 bucle voz: 2 turnos, barge-in en el primero, contexto conservado
mkdir -p "$TMP/voz"; printf 'hola chase\ncuanto cafe hay\n' > "$TMP/voz/entrada.txt"
cat > "$TMP/tts-lento.sh" <<'EOF'
#!/bin/sh
cat >/dev/null; sleep 5
EOF
chmod +x "$TMP/tts-lento.sh"
( sleep 0.3; touch "$TMP/voz/interrumpir" ) &
CHASE_STT_CMD="$TMP/stt-mock.sh" CHASE_TTS_CMD="$TMP/tts-lento.sh" timeout 20 "$BIN/chase-bucle-voz" "$TMP/voz" 1 > "$TMP/bucle.txt" || falla D62-corre
grep -q "barge-in" "$TMP/bucle.txt" && grep -q "chase:" "$TMP/voz/contexto.txt" || falla D62-bargein
CHASE_STT_CMD= CHASE_TTS_CMD= "$BIN/chase-bucle-voz" "$TMP/voz" 2>/dev/null && falla D62-sin-stt
pasa "D62 bucle voz con barge-in y bloqueo sin STT"

# D84/D87 registros: staging por SO sin tocar el sistema; abrir-con encola
for so in linux windows macos; do
  "$BIN/instalar-registros.sh" "$so" "$TMP/staging-$so" | grep -q "nada se instalo" || falla "D84-$so"
done
[ -f "$TMP/staging-linux/chase-abrir-con.desktop" ] && grep -q "MimeType=" "$TMP/staging-linux/chase-abrir-con.desktop" || falla D87-desktop
grep -q "Abrir con Chase" "$TMP/staging-windows/chase-abrir-con.reg" || falla D87-reg
grep -q "com.chase.bandeja" "$TMP/staging-macos/com.chase.bandeja.plist" || falla D84-plist
echo pdf > "$TMP/informe.pdf"
CHASE_COLA_ABRIR="$TMP/cola.log" "$BIN/chase-abrir-con" "$TMP/informe.pdf" | grep -q "tipo=conocido" || falla D87-abrir
pasa "D61/D84/D87 plantillas staging 3 SO + abrir-con"

echo "TOTAL: $ok grupos OK"
