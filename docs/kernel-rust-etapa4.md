# Kernel Rust: compuerta de etapa 4 (issue como documento)

[Español](kernel-rust-etapa4.md) · [English](kernel-rust-stage4.en.md)

> Borrador de issue preparado el 2026-12-17 a partir de la revisión del
> repo, guardado como documento en vez de abrirse en GitHub: abrirlo es
> decisión de Lucas Mateo Tabares Franco. Título sugerido:
> `kernel-rust: cerrar etapa 4 con compuerta seguir/pausar medible
> (paginación, IDT, temporizador)`.

## Contexto verificado

El kernel Rust está en etapa 3 real: un solo `kernel-rust/src/main.rs`
de 1.015 líneas, Rust `no_std`, UEFI x86_64, cero crates externos,
paquete `0.3.0`; `ExitBootServices` real, asignador bump con arena
máxima de 64 MiB, framebuffer GOP con fuente 5x7, teclado PS/2 por
sondeo, serial COM1 y shell `chase>`. CI lo construye y lo arranca en
QEMU/OVMF tecleando comandos tras salir de boot services. Límites: sin
paginación propia, sin IDT ni temporizador, asignador sin liberación,
sin drivers de disco/USB/red, sin sistema de archivos ni espacio de
usuario; Chase (Go) no corre encima. Deuda visible: 31 `unsafe` y 16
`static mut` en un solo archivo.

Alpine sigue siendo el producto de ChaseOS. Este documento mantiene el
kernel como experimento acotado con compuerta de decisión, no como
segundo frente sin límite.

## Objetivo

Cerrar la etapa 4 en 4 semanas, máximo 10 % del esfuerzo total, o
pausar el kernel como semilla documentada si la compuerta no se supera.

## Alcance incluido

- [ ] Paginación propia con regiones W^X.
- [ ] IDT con diagnóstico legible de excepciones y page fault, sin
      triple fault silencioso.
- [ ] Temporizador estable, frecuencia declarada y desviación medida
      durante 60 segundos.
- [ ] Teclado por interrupción o justificación escrita del sondeo.
- [ ] Asignador con liberación/reutilización y agotamiento declarado
      sin corrupción.
- [ ] Inventario `unsafe` completo, cada bloque con invariante y
      justificación; conteo antes/después.
- [ ] Prueba QEMU en CI extendida a los marcadores de etapa 4.

## Fuera de alcance

Drivers de disco/USB/red, sistema de archivos, persistencia, espacio
de usuario/syscalls y correr Chase encima. Abrir cualquiera antes de
superar la compuerta es motivo de pausa, no de ampliación.

## Criterios de aceptación

- [ ] CI QEMU verde en cada commit del kernel durante la ventana.
- [ ] Arranque y respuesta en 3 PC reales distintos, con modelo,
      firmware, RAM, pantalla y teclado registrados.
- [ ] Si a las 4 semanas no cierra, o compite con endurecer Alpine, se
      pausa y queda como semilla documentada.

Ver también: [kernel Rust, hoja de ruta](kernel-rust.md).
