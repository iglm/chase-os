# ChaseOS live and guided installer — alongside Windows or whole disk

[Español](live-e-instalador.md) · [English](live-and-installer.en.md)

Author: Lucas Mateo Tabares Franco · MIT License · 2026-12-16

> **Lucas's idea:** like installing Linux, ChaseOS must be tryable
> live from USB —the whole system running without touching the
> disk— and from there, with one button or simple command, install
> onto the computer: **alongside Windows** or **taking the whole
> disk**. That guided installation is indispensable, in today's
> Alpine version and in the native Rust path alike.

## The three options, in plain language

Booting from USB already puts ChaseOS in **live mode**: the full
system running in RAM, Chase on console or desktop, internal disk
untouched. From there, `chase-install` (terminal) or the **Install
ChaseOS** button (`chase desktop`; contract: the button runs
`chase-install`) offers:

1. **Try without installing.** Stay live from USB. Nothing is
   written to disk; brain and config live in `CHASEDATA`/`ChaseUSB/`.
   Read-only traffic light: `chase-semaforo` — see
   [try-without-touching-disk.en.md](try-without-touching-disk.en.md).
2. **Install alongside Windows (dual boot).** Windows stays intact;
   at power-on you choose Windows or ChaseOS.
3. **Install taking the whole disk.** For dedicated old PCs: erases
   the chosen disk, with explicit typed confirmation.

## Safety: what the installer never does

- **Never shrinks the Windows partition by itself.** Alongside
  Windows it installs only into *unallocated* free space (16 GB
  minimum). If there is none, it guides the person to shrink the
  volume from Windows itself (Disk Management), reboot Windows once,
  and boot the USB again.
- **BitLocker:** keep the recovery key at hand. ChaseOS never asks
  for it or stores it.
- **Backup first**, always, before any installation.
- **Plan before writing:** by default `chase-install` only detects
  and shows the verified plan. Real writing requires root, explicit
  activation, and a typed confirmation phrase.
- **Read-only preflight, exportable plan:**
  `chase-install preflight junto --exportar plan.txt` (or `todo`)
  mounts and writes nothing except that plan, and declares each
  blocker on its own `BLOQUEO=` line: hibernated or unverified
  Windows (writing beside a hibernated NTFS corrupts it),
  missing/ambiguous/<100 MiB ESP, ambiguous Windows/`CHASEDATA`/disk,
  active or unverified BitLocker, and insufficient free space.
  `RESULTADO=LISTO|BLOQUEADO`, exit 0/3.
- **`CHASEDATA` by UUID and manifest, not label alone:** the
  partition is adopted only when its UUID matches the
  `chaseos-manifiesto.env` stored on it (created atomically the first
  time on an empty or already-Chase partition). Two `CHASEDATA`
  partitions, a clone with a different UUID, foreign data under the
  label, or a missing UUID fall back to a declared RAM session; with
  several sticks, `CHASEDATA_UUID=<uuid>` pins the exact one.
- The existing EFI partition is reused and a "ChaseOS" boot entry is
  added; Windows remains an option.
- Secure Boot and UEFI/BIOS boot are detected and declared; nothing
  untested on that machine is promised.

## Honest status per path

| Path | Live | Installer |
|---|---|---|
| **Alpine (today)** | Diskless USB, Chase on console/desktop, `CHASEDATA` persistence | `chase-install` with detection, plans for all 3 options, and brakes; alongside-Windows writing locked until real-hardware test with backup |
| **Native Rust** | Stage 1 in QEMU; real live when display, disk, and network are verified | Same experience contract: try, alongside Windows, or whole disk; not promised before it is tested |

One experience across both paths; the base changes, not what the
person sees or is asked.

## Are we on the right language path?

Yes — recommendation with alternatives examined:

- **Rust for the native kernel:** the right language for an OS from
  scratch today —memory control without a garbage collector, safety
  without losing speed, UEFI ecosystem, real precedent (Redox OS,
  Rust parts of the Linux kernel).
- **Go for Chase, the agent:** single binary, fast to develop,
  already mature; Go is not a kernel language and should not be here.
- **POSIX shell as Alpine glue:** the guided installer and live boot
  are small, auditable, dependency-free scripts; as the Rust path
  matures, that logic migrates to Rust without changing the
  experience.
- **Discarded for now:** C (more memory risk, no advantage for a
  small team), Zig (promising, smaller OS ecosystem), Go for the
  kernel (expects an OS underneath; experiments exist, not the
  serious route).

Conclusion: Alpine working today, Rust being born separately, Go as
the agent in both. No friction, no rewriting what already serves.
