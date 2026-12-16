# ChaseOS desde cero en Rust — vía nativa

[Español](kernel-rust.md) · [English](kernel-rust.en.md)

Autor: Lucas Mateo Tabares Franco · Licencia MIT

Decisión de Lucas (2026-12-16): **la ruta Alpine queda como está**,
es el producto que funciona hoy, y en paralelo **comienza el sistema
operativo desde cero escrito en Rust**. Ninguna de las dos rutas
rompe a la otra ni toca al agente Chase (`iglm/chase`, Go).

## Por qué Rust y no Go para el núcleo

Go espera un sistema operativo debajo: memoria, hilos, archivos y
red se los da otro. Un núcleo desde cero tiene que crear todo eso y
hablarle directo al hardware. Rust da control total de la memoria
sin recolector de basura y seguridad sin perder velocidad; por eso
Redox OS y partes del kernel de Linux ya se escriben en Rust. Chase
sigue en Go como agente: el núcleo Rust sería la base, no su reemplazo.

## Etapa 1 — semilla del núcleo (esto ya existe)

`kernel-rust/` es un binario UEFI x86_64 `no_std`, con **cero crates
externos**, que el firmware carga desde `EFI/BOOT/BOOTX64.EFI`:

- Punto de entrada propio (`efi_main`), sin sistema operativo debajo.
- Consola doble: texto UEFI en pantalla y serial COM1 (capturable en
  QEMU, silencioso si el hardware no tiene UART).
- Lee el mapa de memoria real del firmware (`GetMemoryMap`) y
  reporta regiones, RAM usable y región libre más grande.
- Imprime el marcador `CHASEOS_RUST_BOOT_OK` solo tras reportar, y
  estaciona el CPU. La prueba en QEMU/OVMF exige ese marcador.

Construir y probar:

```sh
rustup target add x86_64-unknown-uefi
sh scripts/build-kernel-rust.sh      # deja kernel-rust/esp/EFI/BOOT/BOOTX64.EFI
sh scripts/test-kernel-rust-qemu.sh  # QEMU + OVMF, exige el marcador serial
```

En una USB real: partición FAT32 con `EFI/BOOT/BOOTX64.EFI` y
arranque UEFI. Todavía no hace nada útil más allá de reportar: es la
semilla verificada, no un sistema operativo completo.

## Hoja de ruta por etapas, cada una verificable

1. **Semilla UEFI** — consola, serial, mapa de memoria. ✅ etapa actual
2. **Salir de boot services + asignador de memoria** propio sobre el
   mapa del firmware, con pruebas en QEMU.
3. **Paginación propia e interrupciones** (IDT, temporizador, teclado).
4. **Consola interactiva mínima** y sistema de archivos de solo
   lectura sobre la partición de datos.
5. **Red cableada** (driver virtio-net en QEMU primero; hardware
   real después, chip por chip, sin prometer Wi-Fi).
6. **Espacio de usuario**: procesos y llamadas al sistema mínimas.
   Aquí hay una verdad que no se esconde: el binario Go de Chase no
   corre sobre metal desnudo; necesitará esta capa de usuario o un
   núcleo de agente portado. Por eso Alpine sigue siendo la ruta de
   producto mientras esta vía madura.

## Límites honestos

- Hoy x86_64 UEFI. ARM y Apple Silicon fuera hasta tener prueba.
- Sin drivers reales todavía: ni disco interno, ni Wi-Fi, ni pantalla
  más allá del texto UEFI.
- Cada etapa entra solo con prueba automática en QEMU y, cuando
  aplique, prueba en hardware real declarada como tal.
