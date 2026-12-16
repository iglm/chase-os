# Changelog

## Sin publicar — 2026-12-16

- Kernel Rust etapa 2: sistema de mero terminal interactivo (prompt `chase>`, comandos ayuda/memoria/eco/version/quien/limpiar/reiniciar/apagar), entrada por consola UEFI, prueba QEMU que teclea comandos por serial y exige respuestas reales. Sin escritorio; aún sobre boot services, Alpine sigue producto.

- Vía nativa: nace `kernel-rust/`, semilla de sistema operativo desde cero en Rust (`no_std`, UEFI x86_64, cero crates externos), consola UEFI + serial, mapa de memoria real, prueba QEMU/OVMF con marcador. La ruta Alpine queda intacta como producto vigente.

## 0.1.0 — 2026-12-16

- Nace ChaseOS como repo hermanito de Chase: capa USB mini sistema operativo separada del agente.
- Rootfs Alpine diskless, persistencia CHASEDATA/ChaseUSB, modos chat/telegram/desktop/scheduler/shell.
- Build determinista del apkovl y tests sin hardware.
