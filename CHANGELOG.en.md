# Changelog

## Unreleased — 2026-12-16

- Rust kernel stage 3: real `ExitBootServices`, own bump allocator (64 MiB arena, `asignador` command verifies 1 MiB byte by byte), GOP screen with own 5x7 font, direct PS/2 keyboard and serial; QEMU test types commands after the firmware exit. 10,240-byte binary, zero crates. Alpine stays the product.

- Rust kernel stage 2: interactive terminal-only system (`chase>` prompt, ayuda/memoria/eco/version/quien/limpiar/reiniciar/apagar commands), UEFI console input, QEMU test that types commands over serial and requires real answers. No desktop; still on boot services, Alpine stays the product.

- Native track: `kernel-rust/` is born, the seed of a from-scratch operating system in Rust (`no_std`, UEFI x86_64, zero external crates), UEFI + serial console, real memory map, QEMU/OVMF test with marker. The Alpine route stays untouched as the working product.

## 0.1.0 — 2026-12-16

- ChaseOS is born as Chase's sibling repo: USB mini operating system layer separated from the agent.
- Alpine diskless rootfs, CHASEDATA/ChaseUSB persistence, chat/telegram/desktop/scheduler/shell modes.
- Deterministic apkovl build and hardware-free tests.
