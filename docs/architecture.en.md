# ChaseOS architecture

[Español](arquitectura.md) · [English](architecture.en.md)

Author: Lucas Mateo Tabares Franco · MIT License

## Boundary between siblings

| Piece | Repo | Responsibility |
|---|---|---|
| Chase | `iglm/chase` | Agent: router, memory, tools, models, channels, brakes |
| ChaseOS | `iglm/chase-os` | USB boot: Alpine diskless, console, network, persistence, mode |

Contract: ChaseOS only consumes the published Chase Linux x86_64
binary and passes environment (`CHASE_PORTABLE_DIR`, `CHASE_CEREBRO`,
`CHASE_ENV_FILE`, `CHASE_INSTANCE_KIND=usb-os`, Telegram role). It
does not patch the agent or duplicate its logic. If Chase changes
its CLI, the adjustment lives here in
`rootfs/usr/local/bin/chase-usb-init`.

## Pieces

- `rootfs/` — apkovl layer: hostname `chaseusb`, inittab with Chase
  on tty1 and rescue on tty2/tty3, DHCP networking, local boot service.
- `rootfs/usr/local/bin/chase-usb-init` — finds persistence
  (`CHASEDATA` or `ChaseUSB/`), creates structure, reads mode, sets
  the safe Telegram role and runs Chase.
- `scripts/build-overlay.sh` — packs rootfs + verified Chase binary
  into a deterministic `chaseusb.apkovl.tar.gz`.
- `tests/test-usb-os.sh` — hardware-free simulation: modes, roles,
  persistence and apkovl contents.

## Honest roadmap

1. Real x86_64 hardware proof (network, console, reboot).
2. Full downloadable USB image, not only the apkovl.
3. Guided Wi-Fi per chip once really tested.
4. ARM/Raspberry Pi only with tested binary and boot.
