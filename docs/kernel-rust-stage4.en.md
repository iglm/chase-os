# Rust kernel: stage 4 gate (issue as a document)

[Español](kernel-rust-etapa4.md) · [English](kernel-rust-stage4.en.md)

> Issue draft prepared on 2026-12-17 from the repository review, kept
> as a document instead of opened on GitHub: opening it is Lucas Mateo
> Tabares Franco's decision. Suggested title:
> `kernel-rust: close stage 4 with a measurable continue/pause gate
> (paging, IDT, timer)`.

## Verified context

The Rust kernel is at real stage 3: a single `kernel-rust/src/main.rs`
of 1,015 lines, Rust `no_std`, UEFI x86_64, zero external crates,
package `0.3.0`; real `ExitBootServices`, bump allocator with a 64 MiB
maximum arena, GOP framebuffer with a 5x7 font, polled PS/2 keyboard,
direct COM1 serial and a `chase>` shell. CI builds it and boots it in
QEMU/OVMF typing commands after exiting boot services. Limits: no own
paging, no IDT or timer, allocator without freeing, no disk/USB/network
drivers, no filesystem or user space; Chase (Go) does not run on top.
Visible debt: 31 `unsafe` and 16 `static mut` in a single file.

Alpine remains the ChaseOS product. This document keeps the kernel as a
bounded experiment with a decision gate, not an unlimited second front.

## Goal

Close stage 4 in 4 weeks, at most 10% of total effort, or pause the
kernel as a documented seed if the gate is not passed.

## Included scope

- [ ] Own paging with W^X regions.
- [ ] IDT with readable exception and page-fault diagnostics, no silent
      triple fault.
- [ ] Stable timer, declared frequency and deviation measured over
      60 seconds.
- [ ] Interrupt-driven keyboard or a written justification for polling.
- [ ] Allocator with freeing/reuse and declared exhaustion without
      corruption.
- [ ] Complete `unsafe` inventory, each block with invariant and
      justification; before/after count.
- [ ] QEMU CI test extended to the stage 4 markers.

## Out of scope

Disk/USB/network drivers, filesystem, persistence, user space/syscalls
and running Chase on top. Opening any of these before passing the gate
is grounds for pausing, not expanding.

## Acceptance criteria

- [ ] QEMU CI green on every kernel commit during the window.
- [ ] Boot and response on 3 distinct real PCs, with model, firmware,
      RAM, display and keyboard recorded.
- [ ] If it does not close in 4 weeks, or competes with hardening
      Alpine, it is paused and remains a documented seed.

See also: [Rust kernel roadmap](kernel-rust.en.md).
