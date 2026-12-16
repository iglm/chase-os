# ChaseOS from scratch in Rust — native track

[Español](kernel-rust.md) · [English](kernel-rust.en.md)

Author: Lucas Mateo Tabares Franco · MIT License

Lucas's decision (2026-12-16): **the Alpine route stays as it is**,
it is the product that works today, and in parallel **the from-scratch
operating system written in Rust begins**. Neither track breaks the
other, and neither touches the Chase agent (`iglm/chase`, Go).

## Why Rust and not Go for the kernel

Go expects an operating system underneath: memory, threads, files
and networking are provided by someone else. A from-scratch kernel
must create all of that and talk directly to the hardware. Rust gives
full memory control with no garbage collector and safety without
losing speed; that is why Redox OS and parts of the Linux kernel are
already written in Rust. Chase stays in Go as the agent: the Rust
kernel would be the base, not its replacement.

## Stage 1 — kernel seed (this exists now)

`kernel-rust/` is a `no_std` UEFI x86_64 binary with **zero external
crates**, loaded by the firmware from `EFI/BOOT/BOOTX64.EFI`:

- Its own entry point (`efi_main`), no operating system underneath.
- Dual console: UEFI text on screen and serial COM1 (capturable in
  QEMU, silent when the hardware has no UART).
- Reads the firmware's real memory map (`GetMemoryMap`) and reports
  regions, usable RAM and the largest free region.
- Prints the `CHASEOS_RUST_BOOT_OK` marker only after reporting, then
  parks the CPU. The QEMU/OVMF test requires that marker.

Build and test:

```sh
rustup target add x86_64-unknown-uefi
sh scripts/build-kernel-rust.sh      # stages kernel-rust/esp/EFI/BOOT/BOOTX64.EFI
sh scripts/test-kernel-rust-qemu.sh  # QEMU + OVMF, requires the serial marker
```

On a real USB stick: a FAT32 partition with `EFI/BOOT/BOOTX64.EFI`
and UEFI boot. It does nothing useful yet beyond reporting: it is the
verified seed, not a complete operating system.

## Staged roadmap, each stage verifiable

1. **UEFI seed** — console, serial, memory map. ✅ current stage
2. **Exit boot services + own memory allocator** over the firmware
   map, tested in QEMU.
3. **Own paging and interrupts** (IDT, timer, keyboard).
4. **Minimal interactive console** and a read-only filesystem over
   the data partition.
5. **Wired networking** (virtio-net driver in QEMU first; real
   hardware later, chip by chip, no Wi-Fi promises).
6. **Userland**: processes and minimal system calls. One truth is
   not hidden here: the Go Chase binary does not run on bare metal;
   it will need this userland layer or a ported agent core. That is
   why Alpine remains the product route while this track matures.

## Honest limits

- x86_64 UEFI today. ARM and Apple Silicon out until proven.
- No real drivers yet: no internal disk, no Wi-Fi, no display beyond
  UEFI text.
- Each stage lands only with an automated QEMU test and, where it
  applies, a declared real-hardware test.
