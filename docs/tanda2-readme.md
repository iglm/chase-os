# Tramo ChaseOS + nativo — tanda 2 (2026-12-17)

Productor C. Ideas **82, 83, 85, 86, 87, 88, 89, D33, D35, D61, D62,
D84, D87** de la cola de 43 (`../triage.csv`, `../../200-ideas.md`).

Todo en POSIX sh + awk: es lo nativo de Alpine/ChaseOS y en esta VM no
hay Go. Sin dependencias nuevas, sin código de terceros, sin claves,
sin gasto. Raíces mockeables por entorno (`CHASE_SYSFS`, `CHASE_PROC`,
`CHASE_DEV`) como en la tanda 1; por defecto todo es lectura o dry-run
y aplicar exige subcomando explícito. Ningún instalador se ejecutó:
los registros por SO van a staging para revisión del dueño.

## Piezas

| Idea | Pieza | Qué hace de verdad |
|---|---|---|
| 82 | `bin/chase-rt-audio` | Plan SCHED_DEADLINE desde quantum/rate, aplicar vía `chrt` con bloqueo declarado si falta permiso, conteo de xruns en log |
| 83 | `bin/chase-afinidad`, `bin/chase-jitter` | Plan/aplicar CPU reservada + IRQ de audio + isolcpus declarado; jitter p50/p99/max y parseo cyclictest |
| 85 | `bin/chase-iommu` | Chequeo de plataforma: unidades, grupos, cmdline, grupo por tarjeta; B-IOMMU si no hay evidencia |
| 86 | `bin/chase-drivers-audio` | Inventario ALSA/USB/Bluetooth/módulos con clase y límites declarados |
| 87 | `bin/chase-dsp` | Fallback CPU determinista (ganancia+saturación), ruta DSP solo si el dueño configura comando, equivalencia muestra a muestra |
| 88 | `bin/chase-dvfs` | Estado DVFS/EPP/runtime-PM/suspensión/wake; aplicar perfil (complementa chase-energia 76) |
| 89 | `bin/chase-hotplug` | Foto/comparar dispositivos, firmware SHA-256 con rechazo de corrupto y rollback A/B |
| D33 | `bin/chase-terminal-segura` + `docs/D33-terminal-permisos.md` | Solo-lectura por defecto, confirmación ligada, historial |
| D35 | `bin/chase-accesibilidad` + plantilla gsettings | Estado de sesión/AT-SPI y validador de planes (accesibilidad>atajo>api>clic, verificación obligada) |
| D61 | `bin/chase-dictado` + atajos | Dictado local con vocabulario propio; atajo global por SO en plantillas |
| D62 | `bin/chase-bucle-voz` | Máquina de estados escucha→responde→habla, barge-in sin perder contexto, silencio físico |
| D84 | plantillas bandeja/autostart/atajo + `bin/instalar-registros.sh` | Registros Linux/Windows/macOS en staging |
| D87 | `bin/chase-abrir-con` + plantillas | Destino «Abrir con Chase» con cola local visible, sin silo |

## Pruebas

`sh tests/run.sh` — 13 grupos con mocks propios en tmp.

## Integración sugerida (integrador)

- ChaseOS: copiar `bin/chase-{rt-audio,afinidad,jitter,iommu,drivers-audio,dsp,dvfs,hotplug}`
  a `integracion/chase-os/rootfs/usr/local/bin/` junto a los de la tanda 1;
  añadir `rt-tests` (cyclictest) y `util-linux` (chrt/taskset) a la imagen.
- Desktop: cablear D33/D35/D62 sobre estos núcleos; construir el
  envoltorio nativo (`chase-bandeja`, `chase-dictado-global`) contra el
  contrato de `docs/D61-D84-D87-registros.md` antes de registrar nada.
