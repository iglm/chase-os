# ChaseOS — agent mini operating system on USB

[Español](README.md) · [English](README.en.md)

Author: Lucas Mateo Tabares Franco · MIT License

**ChaseOS is the sibling repo of [Chase](https://github.com/iglm/chase).**
Chase remains the agent: a single lightweight Go binary, your own
Markdown brain, local tools first and a model only when needed.
ChaseOS does not change that design: it is only the minimal shell
that boots an x86_64 computer from USB and puts Chase directly on
the console, like an agent mini operating system, installing
nothing on the internal disk.

The split is deliberate: the agent evolves in `iglm/chase` and the
boot, persistence and hardware layer evolves here, without putting
operating-system logic inside the agent or agent logic inside boot.

## Vision and showcase

The full vision — two paths (Alpine today, native Rust tomorrow), lightweight terminal-only edition and desktop edition, old PCs as the first frontier and monetization after the project is solid — is in [docs/vision.en.md](docs/vision.en.md). The public showcase with installers and repos is [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) (source in `site/`).

The canonical interconnection map between Chase, ChaseOS, GemBridge and the other siblings — contracts, netinstall-style setup with nothing preloaded, and technical feedback — is in [docs/ecosystem-interconnections.en.md](docs/ecosystem-interconnections.en.md).

Chase as a local-model provider and manager — viability versus Ollama, staged design and why it is a module today rather than a new repo — is in [docs/chase-local-model-provider.en.md](docs/chase-local-model-provider.en.md).

The six strategies applied — human friction, validation rings, three lanes, Spanish tests, traceability, and graceful degradation — are in [docs/six-strategies-applied.en.md](docs/six-strategies-applied.en.md).

The Gemini second opinion already applied — 30/90-day focus, evidence levels, security gates, and Rust kernel pause criteria — is in [docs/gemini-second-opinion-applied.en.md](docs/gemini-second-opinion-applied.en.md).

## How it works

- Minimal Alpine Linux diskless runs in RAM from the USB stick.
- A `chaseusb.apkovl.tar.gz` layer (apkovl) places Chase at
  `/usr/local/bin/chase` and opens it on tty1.
- Wired networking via DHCP (`eth0`) at boot.
- Persistence outside RAM: a partition labelled `CHASEDATA`
  (recommended) or a `ChaseUSB/` folder on the boot partition.
  `config/chase.env`, `cerebro/` and the boot mode live there.
- Safe Telegram by default: chat mode stays `standby` so it never
  steals messages from another instance; only explicit `telegram`
  mode becomes the single active bot poller.

## Modes

`chase-usb-mode.txt` on the persistence decides the mode: `chat`
(default), `telegram`, `desktop`, `scheduler` or `shell` (rescue).
Details in [docs/architecture.en.md](docs/architecture.en.md).

## Build the layer

Download the Linux x86_64 binary from a
[Chase release](https://github.com/iglm/chase/releases), verify its
published SHA-256, then:

```sh
sh scripts/build-overlay.sh /path/to/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

USB preparation and boot: [docs/usb-guide.en.md](docs/usb-guide.en.md).

## Native track: from-scratch operating system in Rust

The Alpine route above is the product that works today and stays
untouched. In parallel, the native track has begun: `kernel-rust/`
is the seed of a `no_std` UEFI x86_64 Rust kernel, zero external
crates, booting with no operating system underneath, reporting the
real memory map and verified in QEMU/OVMF by a serial marker. Stage
1 of a staged roadmap; it does not run the agent yet. Details:
[docs/kernel-rust.en.md](docs/kernel-rust.en.md).

## Honest limits

- x86_64 (Intel/AMD) today. ARM, Raspberry Pi and Apple Silicon out.
- Wired networking is the reliable path; Wi-Fi depends on the chip
  and is not promised on every laptop.
- The USB holds keys in `config/chase.env`: treat it as a key,
  encrypted backup and rotation if lost.
- Real-hardware proof per machine is still pending: boot a concrete
  USB stick and confirm networking, console and persistence after
  reboot. The layer is tested without hardware by
  `tests/test-usb-os.sh`.

## Donations

If ChaseOS helps you, you can support the work of Lucas Mateo Tabares Franco:

- Binance Pay UID: `73300140`
- USDT (BEP20): `0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC: `16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX (Tron/TRC20, minimum >0,99 TRX): `TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

## Live and guided installer

Try without installing from USB, install alongside Windows (dual
boot), or take the whole disk: `chase-install` detects, shows the
plan, and never shrinks the Windows partition by itself. Detail:
[docs/live-and-installer.en.md](docs/live-and-installer.en.md).
