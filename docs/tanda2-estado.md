# Estado honesto por idea — tramo ChaseOS + nativo (tanda 2)

Evidencia: `sh tests/run.sh` = 13/13 grupos OK en esta VM (mocks).
Nada de esto prueba hardware: donde la idea exige equipo real, queda
declarado y no se finge.

- **82 aplicable-con-trabajo (avance real):** plan SCHED_DEADLINE +
  aplicar con `chrt` + conteo xruns probados. Falta: 1 h al 90 % sin
  xruns en hardware, herencia de prioridad verificada en el kernel de
  la imagen, scheduler en el kernel Rust (sigue sin existir).
- **83 aplicable-con-trabajo (avance real):** afinidad CPU/IRQ y
  medición jitter (p99, cyclictest) probados con mocks/fixtures.
  Falta: jitter p99 <50 µs medido en equipo real con núcleo aislado
  (isolcpus exige reinicio con cmdline nuevo).
- **85 aplicable-con-trabajo (chequeo):** detección IOMMU honesta en
  ambos sentidos. Falta: buffers fijados/revocación en driver y prueba
  de inyección de fallos; eso es kernel+hardware.
- **86 aplicable-con-trabajo (inventario):** clasifica lo presente y
  declara lo ausente. Falta: drivers I2S/PDM, USB y BLE Audio estables
  en hardware de cada clase.
- **87 aplicable-con-trabajo (fallback):** ruta CPU determinista y
  equivalencia contra ruta DSP configurable. Falta: DSP/NPU objetivo
  definido y medición de consumo/CPU en ese hardware.
- **88 aplicable-con-trabajo (avance real):** DVFS/EPP + runtime PM de
  audio aplicados sobre mock; wake-on-voice declarado B-HARDWARE sin
  fuente de despertar. Falta: consumo en reposo y despertar <500 ms
  en laptop real.
- **89 aplicable-con-trabajo (avance real):** hotplug diff, firmware
  con SHA-256 y rollback A/B probados; corrupto rechazado. Falta:
  firma de fabricante (B-CLAVE, claves de Lucas) y 100 ciclos de
  hotplug en hardware sin fugas ni panic.
- **D33 aplicada-ahora (núcleo):** permisos, confirmación ligada e
  historial probados; falta cablear la superficie en la UI desktop.
- **D35 aplicable-con-trabajo (capa):** validador de planes y chequeo
  de sesión/AT-SPI; ejecutar sobre apps reales exige sesión gráfica
  del dueño (B-SESION-GRAFICA aquí) y la prueba 9/10 de la idea.
- **D61 aplicable-con-trabajo:** núcleo de dictado con vocabulario
  probado; atajo global registrado solo como plantilla/staging,
  falta envoltorio nativo + STT local real en el equipo.
- **D62 aplicable-con-trabajo:** bucle con barge-in y silencio físico
  probado con mocks propios; falta STT/TTS locales reales y la
  conversación de 10 min con interrupciones.
- **D84 aplicable-con-trabajo:** plantillas bandeja/atajo de 3 SO en
  staging; falta el envoltorio nativo `chase-bandeja` y registrar en
  el equipo del dueño (no se ejecutó ningún instalador).
- **D87 aplicable-con-trabajo:** núcleo abrir-con + registros Linux/
  Windows en staging, macOS declarado dependiente de `.app`; falta
  registrar en el SO real y abrir PDF/Excel desde el explorador.
