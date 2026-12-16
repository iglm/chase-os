# ChaseOS desde cero en Rust — sistema de mero terminal

[Español](kernel-rust.md) · [English](kernel-rust.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT

Decisión de Lucas (2026-12-16): **la ruta Alpine queda como está**,
es el producto que funciona hoy, y en paralelo **comienza el sistema
operativo desde cero escrito en Rust**. Ese mismo día Lucas preguntó
si no se podía un sistema operativo **de mero terminal**, sin
escritorio: sí se puede, y esa es exactamente la forma de esta vía.
Nada de ventanas ni ratón: consola de texto, teclado y comandos,
como DOS o la edición terminal de Alpine. Ninguna de las dos rutas
rompe a la otra ni toca al agente Chase (`iglm/chase`, Go).

## Por qué Rust y no Go para el núcleo

Go espera un sistema operativo debajo: memoria, hilos, archivos y
red se los da otro. Un núcleo desde cero tiene que crear todo eso y
hablarle directo al hardware. Rust da control total de la memoria
sin recolector de basura y seguridad sin perder velocidad; por eso
Redox OS y partes del kernel de Linux ya se escriben en Rust. Chase
sigue en Go como agente: el núcleo Rust sería la base, no su reemplazo.

## Etapa 3 — solos con la máquina (esto ya existe)

El 2026-12-16 Lucas ordenó terminar lo de Rust y la etapa 3 quedó
hecha y probada el mismo día: el kernel ahora llama
`ExitBootServices` y el firmware desaparece. Desde ahí todo es
propio: asignador de memoria bump sobre la región convencional más
grande del mapa (arena de 64 MiB; el comando `asignador` reserva
1 MiB, escribe un patrón y lo verifica byte a byte en vivo),
pantalla de texto dibujada a mano en el framebuffer GOP con fuente
5x7 propia (mayúsculas en pantalla, texto exacto por serial),
teclado PS/2 por sondeo y serial COM1 directo. El marcador
`CHASEOS_RUST_EXIT_BOOT_OK` solo sale tras una salida real de boot
services, y la prueba QEMU teclea `ayuda`, `eco`, `memoria`,
`version` y `asignador` **después** de esa salida exigiendo las
respuestas. Binario: 10.240 bytes, cero crates.

## Etapa 2 — terminal interactiva (historia)

`kernel-rust/` es un binario UEFI x86_64 `no_std`, con **cero crates
externos**, que el firmware carga desde `EFI/BOOT/BOOTX64.EFI`
(5.632 bytes en la prueba del 2026-12-16). Al arrancar muestra el
banner, reporta la RAM real y deja un prompt interactivo:

```text
ChaseOS Rust - sistema de mero terminal (etapa 2)
Sin escritorio ni ventanas: consola, teclado y serial.
memory map: 110 regions, usable RAM 207 MiB, largest free region 163 MiB
Escribe ayuda y pulsa Enter.
chase> ayuda
comandos:
  ayuda | help      esta lista
  memoria           RAM real segun el firmware
  eco <texto>       repite el texto
  version           que es este sistema
  quien             para quien y por que existe
  limpiar | clear   limpia la pantalla
  reiniciar         reinicia el equipo
  apagar            apaga el equipo
chase>
```

Cómo funciona por dentro, sin humo:

- Punto de entrada propio (`efi_main`), sin sistema operativo debajo.
- Salida por la consola de texto UEFI. El firmware con consola
  serial (OVMF en QEMU) la espeja al serial, así la terminal se usa
  igual por pantalla o por línea serial. Escribir además directo al
  UART duplicaba e interleaba cada línea; la prueba lo cazó y se
  corrigió. El serial directo queda para marcadores y pánicos.
- Entrada solo por `SimpleTextInput` de UEFI: el teclado real en un
  PC y el terminal serial del firmware en QEMU. Sondear también el
  UART entregaba cada tecla dos veces e interleaba los comandos;
  la prueba lo cazó y se corrigió a una sola fuente de entrada.
- Lee el mapa de memoria real del firmware (`GetMemoryMap`) al
  arrancar y cuando se pide `memoria`.
- `reiniciar` y `apagar` usan `ResetSystem` del firmware.
- Marcadores honestos: `CHASEOS_RUST_BOOT_OK` tras banner y memoria,
  `CHASEOS_RUST_TERMINAL_OK` tras el primer prompt. La prueba en
  QEMU espera el marcador, **teclea comandos reales por serial**
  (`ayuda`, `eco hola-chaseos-terminal`, `memoria`, `version`) y
  exige sus respuestas reales antes de decir que pasó.

Construir y probar:

```sh
rustup target add x86_64-unknown-uefi
sh scripts/build-kernel-rust.sh      # deja kernel-rust/esp/EFI/BOOT/BOOTX64.EFI
sh scripts/test-kernel-rust-qemu.sh  # QEMU + OVMF, teclea comandos y exige respuestas
```

En una USB real: partición FAT32 con `EFI/BOOT/BOOTX64.EFI` y
arranque UEFI. Es una terminal de verdad, pero todavía pequeña: es
la etapa 2 verificada, no un sistema operativo completo.

## Qué impide «terminarlo» hoy, dicho en claro

No lo impide la terminal: de mero terminal es más fácil, no más
difícil, porque no hay escritorio que construir. Lo que falta es
todo lo que un sistema operativo hace por debajo y que hoy todavía
nos presta el firmware UEFI:

1. **Paginación propia e interrupciones** (IDT, temporizador,
   teclado por interrupción): salir de boot services y el asignador
   ya están hechos en la etapa 3; falta la capa de debajo.
2. **Drivers propios**: disco, red cableada primero (virtio-net en
   QEMU; hardware real chip por chip, sin prometer Wi-Fi), USB.
3. **Sistema de archivos** y persistencia propia.
4. **Espacio de usuario**: procesos y llamadas al sistema. Aquí hay
   una verdad que no se esconde: el binario Go de Chase no corre
   sobre metal desnudo; necesitará esta capa de usuario o un núcleo
   de agente portado a Rust. Por eso Alpine sigue siendo la ruta de
   producto mientras esta vía madura, etapa por etapa verificada.

## Hoja de ruta por etapas, cada una verificable

1. **Semilla UEFI** — consola, serial, mapa de memoria. ✅
2. **Terminal interactiva** — prompt `chase>`, comandos reales,
   prueba QEMU tecleando por serial. ✅
3. **Salir de boot services + asignador de memoria** propio sobre el
   mapa del firmware, pantalla GOP y teclado PS/2 propios, con
   prueba QEMU tecleando tras la salida. ✅ etapa actual
4. **Paginación propia e interrupciones** (IDT, temporizador, teclado).
5. **Sistema de archivos de solo lectura** sobre la partición de datos.
6. **Red cableada** (driver virtio-net en QEMU primero; hardware
   real después, chip por chip, sin prometer Wi-Fi).
7. **Espacio de usuario**: procesos y llamadas al sistema mínimas,
   hasta que el agente Chase pueda vivir encima.

## Límites honestos

- Hoy x86_64 UEFI. ARM y Apple Silicon fuera hasta tener prueba.
- Ya salió de boot services (etapa 3): pantalla GOP, teclado PS/2,
  serial y asignador propios. Sin drivers propios de disco, red ni
  Wi-Fi todavía, sin paginación/IDT propios y sin espacio de
  usuario: el agente Chase aún no corre encima.
- Cada etapa entra solo con prueba automática en QEMU y, cuando
  aplique, prueba en hardware real declarada como tal.
