# Changelog

## Sin publicar — 2026-12-16

- ISO booteable con Chase v0.22.3 precargado (escritorio liviano y
  solo terminal, Alpine 3.25.1 diskless), publicada en
  chase.lucasmateo.cloud/descargas con SHA-256 por archivo. Probada
  en QEMU UEFI/BIOS hasta escritorio y consola; hardware real por
  modelo pendiente. La versión precargada es 0.22.3 fijada, no la
  última de Chase.
- Documentación honesta y cableada: README ES/EN con ISO y Secure
  Boot, avisos llanos de cifrado/BitLocker/Secure Boot en la guía
  USB, licencias de la cadena firmada y enlaces relativos verificados.

- ISO Secure Boot: `scripts/build-iso.sh --secure-boot` (escritorio y
  terminal) con cadena firmada Ubuntu 24.04 LTS — shim 15.8 firmado
  por Microsoft, GRUB 2.12 y kernel 7.0.0-44 firmados por Canonical,
  módulos firmados en el modloop, userspace Alpine intacto. Nace del
  «Secure Boot Violation» real en el PC de Lucas: la ISO normal sigue
  sin firmar porque Alpine no publica artefactos firmados. Probado en
  QEMU/OVMF con Secure Boot y claves Microsoft hasta login (ambas
  ediciones), más UEFI sin Secure Boot y BIOS; la ISO normal falla en
  esa misma prueba (Access Denied) como control negativo. ISOs
  publicadas junto a las normales en chase.lucasmateo.cloud/descargas.
  Límite: la instalación a disco aún no instala la cadena firmada.

- Kernel Rust etapa 3: `ExitBootServices` real, asignador bump propio (arena 64 MiB, comando `asignador` verifica 1 MiB byte a byte), pantalla GOP con fuente 5x7 propia, teclado PS/2 y serial directos; prueba QEMU teclea comandos tras la salida del firmware. Binario 10.240 bytes, cero crates. Alpine sigue producto.

- Kernel Rust etapa 2: sistema de mero terminal interactivo (prompt `chase>`, comandos ayuda/memoria/eco/version/quien/limpiar/reiniciar/apagar), entrada por consola UEFI, prueba QEMU que teclea comandos por serial y exige respuestas reales. Sin escritorio; aún sobre boot services, Alpine sigue producto.

- Vía nativa: nace `kernel-rust/`, semilla de sistema operativo desde cero en Rust (`no_std`, UEFI x86_64, cero crates externos), consola UEFI + serial, mapa de memoria real, prueba QEMU/OVMF con marcador. La ruta Alpine queda intacta como producto vigente.

## 0.1.0 — 2026-12-16

- Nace ChaseOS como repo hermanito de Chase: capa USB mini sistema operativo separada del agente.
- Rootfs Alpine diskless, persistencia CHASEDATA/ChaseUSB, modos chat/telegram/desktop/scheduler/shell.
- Build determinista del apkovl y tests sin hardware.
