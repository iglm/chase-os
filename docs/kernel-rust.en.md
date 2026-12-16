# ChaseOS from scratch in Rust — a terminal-only system

[Español](kernel-rust.md) · [English](kernel-rust.en.md)

Author: Lucas Mateo Tabares Franco · MIT License

Lucas's decision (2026-12-16): **the Alpine route stays as it is**,
it is the product that works today, and in parallel **the
from-scratch operating system written in Rust begins**. That same
day Lucas asked whether a **terminal-only** operating system, with
no desktop, was possible: yes, and that is exactly the shape of
this track. No windows, no mouse: a text console, a keyboard and
commands, like DOS or the Alpine terminal edition. Neither track
breaks the other, and neither touches the Chase agent
(`iglm/chase`, Go).

## Why Rust and not Go for the kernel

Go expects an operating system underneath: memory, threads, files
and networking are provided by someone else. A from-scratch kernel
must create all of that and talk directly to the hardware. Rust
gives full memory control with no garbage collector and safety
without losing speed; that is why Redox OS and parts of the Linux
kernel are already written in Rust. Chase stays in Go as the agent:
the Rust kernel would be the base, not its replacement.

## Stage 3 — alone with the machine (this exists now)

On 2026-12-16 Lucas ordered the Rust work finished and stage 3 was
done and tested the same day: the kernel now calls
`ExitBootServices` and the firmware is gone. From there everything
is its own: a bump memory allocator over the largest conventional
region of the map (64 MiB arena; the `asignador` command allocates
1 MiB, writes a pattern and verifies it byte by byte, live), a
text screen drawn by hand into the GOP framebuffer with its own
5x7 font (uppercase on screen, exact text over serial), PS/2
keyboard polling and direct COM1 serial. The
`CHASEOS_RUST_EXIT_BOOT_OK` marker is printed only after a real
exit from boot services, and the QEMU test types `ayuda`, `eco`,
`memoria`, `version` and `asignador` **after** that exit and
requires the answers. Binary: 10,240 bytes, zero crates.

## Stage 2 — interactive terminal (history)

`kernel-rust/` is a `no_std` UEFI x86_64 binary with **zero
external crates**, loaded by the firmware from
`EFI/BOOT/BOOTX64.EFI` (5,632 bytes in the 2026-12-16 test). On
boot it shows the banner, reports the real RAM and leaves an
interactive prompt:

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

How it works inside, no smoke:

- Its own entry point (`efi_main`), no operating system underneath.
- Output through the UEFI text console. Firmware with a serial
  console (OVMF in QEMU) mirrors it to serial, so the terminal
  works the same on screen or over a serial line. Also writing
  straight to the UART doubled and interleaved every line; the
  test caught it and it was fixed. Direct serial is reserved for
  markers and panics.
- Input only through UEFI `SimpleTextInput`: the real keyboard on
  a PC and the firmware serial terminal in QEMU. Also polling the
  UART delivered every keystroke twice and interleaved commands;
  the test caught it and input was fixed to a single source.
- Reads the firmware's real memory map (`GetMemoryMap`) on boot
  and whenever `memoria` is typed.
- `reiniciar` (reboot) and `apagar` (shutdown) use the firmware
  `ResetSystem`.
- Honest markers: `CHASEOS_RUST_BOOT_OK` after banner and memory,
  `CHASEOS_RUST_TERMINAL_OK` after the first prompt. The QEMU test
  waits for the marker, **types real commands over serial**
  (`ayuda`, `eco hola-chaseos-terminal`, `memoria`, `version`) and
  requires their real answers before saying it passed.

Build and test:

```sh
rustup target add x86_64-unknown-uefi
sh scripts/build-kernel-rust.sh      # stages kernel-rust/esp/EFI/BOOT/BOOTX64.EFI
sh scripts/test-kernel-rust-qemu.sh  # QEMU + OVMF, types commands, requires answers
```

On a real USB stick: a FAT32 partition with `EFI/BOOT/BOOTX64.EFI`
and UEFI boot. It is a real terminal, but still small: verified
stage 2, not a complete operating system.

## What stops "finishing it" today, said plainly

The terminal is not the obstacle: terminal-only is easier, not
harder, because there is no desktop to build. What is missing is
everything an operating system does underneath that the UEFI
firmware still lends us today:

1. **Exit boot services** and stand alone on the machine: our own
   memory allocator, paging and interrupts (IDT, timer, keyboard).
2. **Our own drivers**: disk, wired networking first (virtio-net
   in QEMU; real hardware chip by chip, no Wi-Fi promises), USB.
3. **A filesystem** and our own persistence.
4. **Userland**: processes and system calls. One truth is not
   hidden here: the Go Chase binary does not run on bare metal; it
   will need this userland layer or an agent core ported to Rust.
   That is why Alpine remains the product route while this track
   matures, verified stage by stage.

## Staged roadmap, each stage verifiable

1. **UEFI seed** — console, serial, memory map. ✅
2. **Interactive terminal** — `chase>` prompt, real commands, QEMU
   test typing over serial. ✅
3. **Exit boot services + own memory allocator** over the firmware
   map, own GOP screen and PS/2 keyboard, QEMU test typing after
   the exit. ✅

4. **Own paging and interrupts** (IDT, timer, keyboard).
5. **Read-only filesystem** over the data partition.
6. **Wired networking** (virtio-net driver in QEMU first; real
   hardware later, chip by chip, no Wi-Fi promises).
7. **Userland**: processes and minimal system calls, until the
   Chase agent can live on top.

## Honest limits

- x86_64 UEFI today. ARM and Apple Silicon out until proven.
- It still lives on firmware boot services: no own disk, network
  or Wi-Fi drivers, and no display beyond UEFI text. Input is the
  firmware keyboard/serial.
- Each stage lands only with an automated QEMU test and, where it
  applies, a declared real-hardware test.
