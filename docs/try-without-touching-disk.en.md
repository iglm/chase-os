# Try ChaseOS without touching the disk — the traffic light

[Español](probar-sin-tocar-disco.md) · [English](try-without-touching-disk.en.md)

Author: Lucas Mateo Tabares Franco · MIT License

Boot the PC from the ChaseOS USB and you are already **trying
it live**: the whole system runs in RAM, Chase answers in the
console or desktop, and **the internal disk is not touched**.
Shut down, remove the USB and the PC is back to normal, Windows
intact. Your cerebro and configuration live on the USB
(`CHASEDATA`/`ChaseUSB`), not on the disk.

## The traffic light: `chase-semaforo`

In the ChaseOS console, one **read-only** command (it mounts
nothing, writes nothing, partitions nothing) translates the
installer preflight into a plain-language traffic light:

```bash
chase-semaforo
```

| Color | Meaning | What to do |
|---|---|---|
| 🟢 **GREEN** — Try without touching the disk | Always safe live from USB | Try it calmly; `chase-install probar` explains it |
| 🟡 **YELLOW** — Install alongside Windows | Preflight found no blockers | Backup off the machine + BitLocker key at hand; exact plan with `chase-install junto` before writing |
| 🔴 **RED** — Alongside Windows not yet | Blockers exist (hibernation, BitLocker, no unallocated space, ESP…) | Live try stays green; fix each `BLOQUEO=` and rerun `chase-semaforo` |
| 🔴 **RED** — Whole disk | Erases Windows and the whole chosen disk | Only a dedicated old PC, verified backup and typed confirmation; plan with `chase-install todo` |

Machine output for scripts: `SEMAFORO_PROBAR=VERDE`,
`SEMAFORO_JUNTO=AMARILLO|ROJO`, `SEMAFORO_TODO=ROJO`,
`SOLO_LECTURA=si`.

## What trying never does

- It never shrinks or writes the Windows partition, never
  touches the EFI or boot order, never asks for or stores your
  BitLocker key.
- Installing is a separate, explicit decision: see
  [live-and-installer.en.md](live-and-installer.en.md) (plan
  before writing, read-only preflight, typed confirmation).
