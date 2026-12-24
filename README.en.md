<div align="center">

[Español](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md) · [हिन्दी](README.hi.md)

# 🐾 ChaseOS

### Agent mini operating system on USB: boot the PC and Chase is already there

**Diskless Alpine Linux in RAM + Chase on the console + persistence on `CHASEDATA`, installing nothing on the internal disk.**

[Showcase](https://chase.lucasmateo.cloud) · [Chase, the agent](https://github.com/iglm/chase)

[![Chase release](https://img.shields.io/badge/Chase-latest%20release-2ea44f)](https://github.com/iglm/chase/releases/tag/v0.58)
[![MIT License](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![Showcase](https://img.shields.io/badge/showcase-chase.lucasmateo.cloud-orange)](https://chase.lucasmateo.cloud)

![Boot architecture: USB, Alpine Linux, Chase and CHASEDATA persistence](docs/assets/arquitectura-arranque.svg)

**Author: Lucas Mateo Tabares Franco · MIT License**

</div>

---

## What ChaseOS is (and what it is not)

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

> **The truth that is not negotiable: Chase does use AI, extremely
> efficiently.** Frequent work is solved with exact local tools at
> 0 tokens; the model steps in only where language or judgment adds
> value. It is never claimed that it "does not use AI".

| Piece | Repo | Single responsibility |
|---|---|---|
| **Chase** | [`iglm/chase`](https://github.com/iglm/chase) | The agent: router, memory, tools, models, channels, brakes |
| **ChaseOS** | `iglm/chase-os` (this repo) | USB boot: diskless Alpine, console, networking, persistence, mode |
| **Rust kernel** | [`kernel-rust/`](kernel-rust/) | From-scratch native track, stage 3 firmware-free: ExitBootServices, own allocator, GOP and PS/2, verified in QEMU |
| **Showcase** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) ([`site/`](site/)) | Installers, repos and public presentation |

---

## Download and install

> **Release honesty:** this repo (`iglm/chase-os`) **does publish its
> own ISO releases**: the current one is
> [ChaseOS v0.57-debian](https://github.com/iglm/chase-os/releases/tag/v0.57-debian)
> (lightweight desktop and terminal-only, each with its `.sha256`).
> The `chaseusb.apkovl.tar.gz` layer still ships inside every Chase
> release. The `-secureboot` variant is built locally with
> `--secure-boot` and is **not** an asset of the v0.52 release.

| What you want | Where it lives | How |
|---|---|---|
| **Bootable ISO with Chase preloaded** (lightweight desktop or terminal-only) | [ChaseOS v0.57-debian release](https://github.com/iglm/chase-os/releases/tag/v0.57-debian) | Write the ISO to a USB stick and boot; detail and limits in [docs/iso-booteable.en.md](docs/iso-booteable.en.md) |
| **USB mini-OS layer** (`chaseusb.apkovl.tar.gz`) | [Latest Chase release](https://github.com/iglm/chase/releases/tag/v0.58) | Download it from that release, verify its published SHA-256 and follow the [USB guide](docs/usb-guide.en.md) |
| **Portable USB** (runs inside an already-booted Windows/Linux/macOS) | Chase release + [portable USB guide](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) | Double-click the launcher; config and brain stay on the USB stick |
| **Prepare the bootable USB step by step** | [docs/usb-guide.en.md](docs/usb-guide.en.md) | Alpine standard x86_64 + overlay at the root + `CHASEDATA` persistence |
| **Try live or install alongside Windows** | [docs/live-and-installer.en.md](docs/live-and-installer.en.md) | `chase-install` detects and shows the plan; it never shrinks Windows by itself |
| **Try without touching the disk (traffic light)** | [docs/try-without-touching-disk.en.md](docs/try-without-touching-disk.en.md) | Read-only `chase-semaforo`: 🟢 try live, 🟡 alongside Windows if preflight allows, 🔴 not yet / whole disk |
| **All installers and repos in one place** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) | Public showcase (source in [`site/`](site/)) |
| **Build the layer yourself** | [`scripts/build-overlay.sh`](scripts/build-overlay.sh) | See "Build the layer" below |

### Boot in 6 steps (summary; detail in the [USB guide](docs/usb-guide.en.md))

1. USB stick of 2 GB or more (8 GB if you will store documents). **Preparing it erases its content**: back up first.
2. Download the Alpine Linux **standard x86_64** image from its official site and verify its checksum.
3. Create the bootable Alpine medium on a FAT32 partition (`setup-bootable` is the official route).
4. Copy `chaseusb.apkovl.tar.gz` from the [Chase release](https://github.com/iglm/chase/releases/tag/v0.58) to the root of the boot partition. The name matters: the hostname is `chaseusb`.
5. Create persistence: a second partition labelled exactly `CHASEDATA` (recommended) or a `ChaseUSB/` folder on the boot partition.
6. Boot from the USB stick (UEFI/BIOS boot menu). The first time, Chase opens `setup` on the console and saves configuration on the USB stick. Never paste keys into chats or repos.

## 📊 ChaseOS v0.57-debian and Chase v0.58: real versions, ISOs and installers

Data verified against the real releases on 2026-12-23: [ChaseOS v0.57-debian](https://github.com/iglm/chase-os/releases/tag/v0.57-debian) is the lightweight Puppy-style Debian trixie bootable ISO (Spanish Xfce, Latin American keyboard, graphical WiFi, Go preinstalled, no preloaded model and no LibreOffice) shipping Chase v0.57 preloaded; [Chase v0.58](https://github.com/iglm/chase/releases/tag/v0.58) is the newest standalone agent, with selectable model sources (Hugging Face, Ollama, API or automatic) and a Go agentic layer. Stated plainly: the ISO ships 0.57 while the standalone agent is at 0.58; they are different versions and are not mixed.

### Current versions compared

| Piece | Version and date | What it is | Where |
|---|---|---|---|
| **ChaseOS** | v0.57-debian · 2026-12-23 | Bootable lightweight Puppy-style Debian operating system with Chase v0.57 preloaded | [release v0.57-debian](https://github.com/iglm/chase-os/releases/tag/v0.57-debian) |
| **Chase** | v0.58 · 2026-12-23 | The lightweight personal agent (single Go binary) for your everyday system, selectable model sources and Go agentic layer | [release v0.58](https://github.com/iglm/chase/releases/tag/v0.58) |

### ChaseOS v0.57-debian ISOs (real sizes)

| Edition | File (direct download) | Real size |
|---|---|---|
| Lightweight Puppy-style Debian (the only recommended one) | [chaseos-0.57-debian-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.57-debian/chaseos-0.57-debian-x86_64.iso) | 1 692 086 272 B |
| SHA-256 of the ISO | [chaseos-0.57-debian-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.57-debian/chaseos-0.57-debian-x86_64.iso.sha256) | 97 B |

#### ⬇️ Which file to download and how to try it in VirtualBox (64-bit, never 32-bit)

**If you do not know which file to download, download only this one:
the desktop ISO
[`chaseos-0.57-debian-x86_64.iso`](https://github.com/iglm/chase-os/releases/download/v0.57-debian/chaseos-0.57-debian-x86_64.iso)
(1,692,086,272 B), the recommended one.** It boots live into a
lightweight desktop with Chase visible. The
[`chaseos-0.57-debian-x86_64.iso`](https://github.com/iglm/chase-os/releases/download/v0.57-debian/chaseos-0.57-debian-x86_64.iso)
(— B) is the secondary, terminal-only edition: only for
very old computers, machines with very little RAM (from 1 GB, versus
2 GB minimum and 4 GB recommended for the desktop), or people who
already know they want console only. The `.sha256` files and
`latest.json` in the table are verification and metadata only: they
boot nothing. Full visual guide with a single download button:
[chase.lucasmateo.cloud](https://chase.lucasmateo.cloud/#descargar-chaseos).

**VirtualBox, step by step** (full guide on the
[showcase](https://chase.lucasmateo.cloud/#virtualbox)):

1. Download the recommended desktop ISO above.
2. In VirtualBox click **New**; name `ChaseOS v0.57-debian`, **Type:
   Linux**, **Version: Other Linux (64-bit)**. **Never a 32-bit
   version**: ChaseOS is x86_64.
3. Memory: **4096 MB recommended** (2048 MB minimum for desktop,
   1024 MB for terminal only). Processors: 2 if your machine allows.
4. Virtual hard disk: dynamically allocated VDI, **16 GB** (live
   mode installs nothing; 16 GB is the installer minimum if you
   later want to install inside the virtual machine).
5. **Settings → Storage**: attach `chaseos-0.57-debian-x86_64.iso` as the
   optical disk.
6. **Settings → System**: EFI is optional (the ISO boots under both
   BIOS and UEFI; do not enable Secure Boot, the normal ISO is not
   signed). Network on NAT.
7. Click **Start** and choose “ChaseOS live – escritorio liviano”
   in the boot menu.

| Setting | Value |
|---|---|
| Type / Version | Linux / **Other Linux (64-bit)**, never 32-bit |
| RAM | 4096 MB recommended · 2048 MB desktop minimum · 1024 MB terminal |
| Virtual disk | Dynamic VDI 16 GB (live mode installs nothing) |
| EFI | Optional: BIOS and UEFI both supported; no Secure Boot |
| Network / optical | NAT · desktop ISO attached as optical disk |

> **Error “kernel requires x86-64, only detected i686”:** you
> created a 32-bit virtual machine and the ChaseOS kernel is 64-bit
> (x86_64); the ISO is not damaged. Fix: power the machine off,
> change **Settings → General → Basic** to Type Linux and Version
> **Other Linux (64-bit)**, or create a new 64-bit machine and
> attach the same ISO. If no “(64-bit)” option appears, enable
> VT-x/AMD-V virtualization in your computer's BIOS/UEFI. Details in
> the [showcase troubleshooting](https://chase.lucasmateo.cloud/#virtualbox-error-i686).
>
> **Honest status:** booting is tested in **QEMU** (UEFI/OVMF and
> BIOS) up to the lightweight desktop and the terminal console.
> Testing in **VirtualBox and on real hardware is still pending**
> until Lucas confirms it boots on his machine.

**USB on a real PC?** Simple Rufus guide and what to do about "Secure Boot Violation" (HP: Esc, F10, disable Secure Boot, F9, pick the USB), tested on real hardware 2026-12-23: [docs/install-usb-rufus-secure-boot.en.md](docs/install-usb-rufus-secure-boot.en.md).

### What do you want? Where is it? How is it used?

| What you want | Where | How |
|---|---|---|
| ISO booteable ChaseOS v0.57-debian | [release v0.57-debian](https://github.com/iglm/chase-os/releases/tag/v0.57-debian) | USB → live · [docs/iso-booteable.md](docs/iso-booteable.md) |
| `chaseusb.apkovl.tar.gz` | [Chase v0.58](https://github.com/iglm/chase/releases/download/v0.58/chaseusb.apkovl.tar.gz) · 9 804 593 B | Alpine + overlay + `CHASEDATA` · [docs/guia-usb.md](docs/guia-usb.md) |
| USB portable Windows/Linux/macOS | [Chase v0.58](https://github.com/iglm/chase/releases/download/v0.58/chase-usb-portable.zip) · 47 275 277 B | [docs/usb-portable.md](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) |
| `chase-install` | [docs/live-e-instalador.md](docs/live-e-instalador.md) | live → junto a Windows / todo el disco; nunca encoge Windows |
| `chase-semaforo` 🟢🟡🔴 | [rootfs/usr/local/bin/chase-semaforo](rootfs/usr/local/bin/chase-semaforo) | 🟢 live · 🟡 junto a Windows · 🔴 todavía no |
| Vitrina / Showcase | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud/) | [site/](site/) |
| `scripts/build-overlay.sh` | [scripts/build-overlay.sh](scripts/build-overlay.sh) | binario Chase verificado → `chaseusb.apkovl.tar.gz` |

### ChaseOS boot flow

```mermaid
flowchart TD
    USB["USB · ISO ChaseOS v0.57-debian o Alpine + chaseusb.apkovl.tar.gz"] --> ALP["Alpine Linux 3.25.1 diskless en RAM"]
    ALP --> DATA{"¿CHASEDATA verificada?"}
    DATA -->|"sí / yes"| PERS["Persistencia CHASEDATA / ChaseUSB"]
    DATA -->|"no"| RAM["Sesión RAM declarada"]
    PERS --> CH["Chase v0.58 en consola / escritorio"]
    RAM --> CH
    CH --> SEM["chase-semaforo 🟢🟡🔴 solo lectura"]
    SEM --> INST["chase-install: live · junto a Windows · todo el disco"]
```

---

## How it works

| Layer | What it does |
|---|---|
| **Diskless Alpine Linux** | Minimal system running in RAM from the USB stick; the internal disk is untouched |
| **`chaseusb.apkovl.tar.gz` overlay** | Places Chase at `/usr/local/bin/chase` and opens it on tty1; tty2/tty3 stay as rescue consoles |
| **Wired DHCP networking (`eth0`)** | Connectivity at boot over the reliable path |
| **`CHASEDATA` / `ChaseUSB/` persistence** | Outside RAM: `config/chase.env`, `cerebro/` and the boot mode live there |
| **Safe Telegram by default** | In `chat` mode it stays `standby` so it never steals messages from another instance; only explicit `telegram` mode is the single active bot poller |

---

## Boot modes

![ChaseOS modes: chat, telegram, desktop, scheduler and shell](docs/assets/modos.svg)

`chase-usb-mode.txt` on the persistence decides the mode. If it does
not exist, it is created with `chat`. To change it, edit that file
from another computer or from the rescue console and reboot.

| Mode | Result | Telegram |
|---|---|---|
| `chat` (default) | Main Chase console on tty1 | `standby`: never steals messages |
| `telegram` | Chase polls the bot as the single active instance | Active: use only if no server/PC polls the same bot |
| `desktop` | Local `chase desktop` interface | Per configuration; chat is the reliable route without a browser |
| `scheduler` | Safe task scheduler only | No chat polling |
| `shell` | Rescue console for maintenance | Off |

Full detail: [docs/architecture.en.md](docs/architecture.en.md).

---

## Alpine today vs. Rust tomorrow

![Chase ecosystem: ChaseOS, Chase, optional GemBridge and showcase](docs/assets/ecosistema.svg)

| | **ChaseOS on Alpine (today)** | **Native Rust ChaseOS (tomorrow)** |
|---|---|---|
| Honest status | Current product: diskless Alpine on USB + Chase on console/desktop | Stage 3 verified in QEMU/OVMF: exited boot services, own allocator, GOP screen and PS/2 keyboard; a laboratory, not a product |
| Base | Minimal Alpine Linux in RAM + apkovl overlay | From-scratch kernel in [`kernel-rust/`](kernel-rust/), zero external crates |
| Agent | Chase (Go) really running | Does not run the agent yet |
| Persistence | `CHASEDATA` / `ChaseUSB/` | Once disk and user space are verified |
| Live and installer | Live from USB + `chase-install` with plans and brakes | Same experience contract; not promised before it is tested |
| Who it is for | Use it today on x86_64 PCs, revive old machines | Build, stage by stage, our own base with no operating system underneath |

The Alpine route is the product that works today and stays
untouched; the Rust track is born in parallel without slowing it
down. Detail: [docs/kernel-rust.en.md](docs/kernel-rust.en.md) and
[docs/vision.en.md](docs/vision.en.md).

---

## Live and guided installer

Like installing Linux: try it live from the USB stick without
touching the disk and, from there, install **alongside Windows**
(dual boot) or **taking the whole disk**. `chase-install` detects,
shows the plan and **never shrinks the Windows partition by
itself**: alongside Windows it only installs into unallocated free
space (minimum 16 GB) and guides you to shrink the volume from
Windows itself if needed. Backup first, always. Detail:
[docs/live-and-installer.en.md](docs/live-and-installer.en.md).

---

## Build the layer

Download the Linux x86_64 binary from a
[Chase release](https://github.com/iglm/chase/releases), verify its
published SHA-256, then:

```sh
sh scripts/build-overlay.sh /path/to/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

The test simulates modes, Telegram roles, persistence and apkovl
contents without hardware. USB preparation and boot:
[docs/usb-guide.en.md](docs/usb-guide.en.md).

---

## Honest limits

| Limit | What it means in practice |
|---|---|
| x86_64 (Intel/AMD) only today | ARM, Raspberry Pi and Apple Silicon are out for now |
| Wired networking is the reliable path | Wi-Fi depends on the chip and is not promised on every laptop |
| The USB stick holds keys in `config/chase.env` | Treat it as a key: encrypted backup and rotation if lost |
| Real-hardware proof per machine still pending | Boot a concrete USB stick and confirm networking, console and persistence after reboot; the layer is tested without hardware by [`tests/test-usb-os.sh`](tests/test-usb-os.sh) |
| Own ISO release in this repo | The v0.57-debian ISO (single Debian file with its `.sha256`, ships Chase v0.57 preloaded) lives in the [ChaseOS releases](https://github.com/iglm/chase-os/releases); the overlay is downloaded from [Chase releases](https://github.com/iglm/chase/releases/tag/v0.58) |
| Rust kernel at stage 3 | Already exited boot services: own allocator, GOP screen and PS/2 keyboard, verified in QEMU typing after the exit; does not run the agent yet and promises no dates |
| Published ISO ships Chase v0.57 preloaded, standalone agent at v0.58 | Declared plainly in `manifiesto.env` (2026-12-23, expires 2026-12-30): pin `CHASE_VERSION=0.58`, `ISO_PUBLICADA_CHASE_VERSION=0.57`, stale-versus-pin state in `latest.json` until the ISO is rebuilt; verified in QEMU UEFI, real-hardware test of this ISO pending |
| Secure Boot for live boot only, no published asset | The `-secureboot` variant is built locally with `--secure-boot` (tested in QEMU/OVMF) and is not part of the v0.52 release; disk installation does not install the signed chain yet |
| Unencrypted persistence | `CHASEDATA` stores keys in plain text: whoever holds the stick can read them; treat it as a key and back up encrypted |
| Dual-boot writing locked | The installer detects and plans; writing alongside Windows awaits real-hardware testing with a backup |

---

## Bilingual documentation map

All documentation exists in Spanish and English, full mirror.

| Topic | Español | English |
|---|---|---|
| Vision: two paths, two editions | [docs/vision.md](docs/vision.md) | [docs/vision.en.md](docs/vision.en.md) |
| Architecture and sibling boundary | [docs/arquitectura.md](docs/arquitectura.md) | [docs/architecture.en.md](docs/architecture.en.md) |
| Step-by-step USB guide | [docs/guia-usb.md](docs/guia-usb.md) | [docs/usb-guide.en.md](docs/usb-guide.en.md) |
| Bootable ISO and Secure Boot | [docs/iso-booteable.md](docs/iso-booteable.md) | [docs/iso-booteable.en.md](docs/iso-booteable.en.md) |
| Native Rust kernel | [docs/kernel-rust.md](docs/kernel-rust.md) | [docs/kernel-rust.en.md](docs/kernel-rust.en.md) |
| Live and guided installer | [docs/live-e-instalador.md](docs/live-e-instalador.md) | [docs/live-and-installer.en.md](docs/live-and-installer.en.md) |
| Try without touching the disk (traffic light) | [docs/probar-sin-tocar-disco.md](docs/probar-sin-tocar-disco.md) | [docs/try-without-touching-disk.en.md](docs/try-without-touching-disk.en.md) |
| Printable USB card | [docs/tarjeta-usb.md](docs/tarjeta-usb.md) | [docs/usb-card.en.md](docs/usb-card.en.md) |
| Rust kernel: stage 4 gate | [docs/kernel-rust-etapa4.md](docs/kernel-rust-etapa4.md) | [docs/kernel-rust-stage4.en.md](docs/kernel-rust-stage4.en.md) |
| Ecosystem interconnections | [docs/interconexiones-ecosistema.md](docs/interconexiones-ecosistema.md) | [docs/ecosystem-interconnections.en.md](docs/ecosystem-interconnections.en.md) |
| Philosophy | [docs/filosofia.md](docs/filosofia.md) | [docs/filosofia.en.md](docs/filosofia.en.md) |
| Licensing and monetization | [docs/licencias-monetizacion.md](docs/licencias-monetizacion.md) | [docs/licensing-monetization.en.md](docs/licensing-monetization.en.md) |
| Six strategies applied | [docs/seis-estrategias-aplicadas.md](docs/seis-estrategias-aplicadas.md) | [docs/six-strategies-applied.en.md](docs/six-strategies-applied.en.md) |
| Gemini second opinion applied | [docs/segunda-opinion-gemini-aplicada.md](docs/segunda-opinion-gemini-aplicada.md) | [docs/gemini-second-opinion-applied.en.md](docs/gemini-second-opinion-applied.en.md) |
| Chase as local-model provider | [docs/chase-proveedor-modelos-locales.md](docs/chase-proveedor-modelos-locales.md) | [docs/chase-local-model-provider.en.md](docs/chase-local-model-provider.en.md) |
| Changelog | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.en.md](CHANGELOG.en.md) |
| Showcase (source) | [site/README.md](site/README.md) | [site/README.en.md](site/README.en.md) |

| Community and project | Link |
|---|---|
| How to contribute | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Code of conduct | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| Security | [SECURITY.md](SECURITY.md) |
| Support | [SUPPORT.md](SUPPORT.md) |
| Third-party notices | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) |
| License | [LICENSE](LICENSE) |

---

## Donations

If ChaseOS helps you, you can support the work of Lucas Mateo Tabares Franco:

- Binance Pay UID: `73300140`
- USDT (BEP20): `0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC: `16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX (Tron/TRC20, minimum >0,99 TRX): `TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

---

<div align="center">

**ChaseOS** · Author: **Lucas Mateo Tabares Franco** · [MIT](LICENSE) License

[Showcase](https://chase.lucasmateo.cloud) · [Chase](https://github.com/iglm/chase) · [Chase releases](https://github.com/iglm/chase/releases/tag/v0.58)

*Chase does use AI, extremely efficiently: local tools first, a model only when needed.*

</div>

---

<!-- m374-mapa-visual -->
## 🗺️ Visual map of the repository

[![Last commit](https://img.shields.io/github/last-commit/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/commits) [![Repo size](https://img.shields.io/github/repo-size/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![Top language](https://img.shields.io/github/languages/top/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE) [![CI](https://github.com/iglm/chase-os/actions/workflows/ci.yml/badge.svg)](https://github.com/iglm/chase-os/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/releases/latest)

This map summarises only what the repository really contains today: 143 files in the tree, main language Shell and MIT licence. The badges above are dynamic GitHub badges (last commit, size and language), not hand-written figures; if the repo changes, the badge changes by itself.

### Architecture and flow at a glance

```mermaid
flowchart LR
  U["USB drive or burned ISO"]
  B["Alpine diskless boot in RAM"]
  CO["Console or light desktop with Chase"]
  P["Persistence on CHASEDATA"]
  K["Experimental Rust kernel (kernel-rust/)"]
  D["Documentation (docs/)"]
  U --> B
  B --> CO
  CO --> P
  P --> CO
  K --> B
  D --> U
```

| What you want | Where it is | How to use it / get in |
|---|---|---|
| Documentation (docs/) | [`docs/`](docs/) | Open the linked folder or file and follow its own README or guide. |
| Experimental Rust kernel (kernel-rust/) | [`kernel-rust/`](kernel-rust/) | Open the linked folder or file and follow its own README or guide. |
| Alpine diskless boot in RAM | [`rootfs-desktop/`](rootfs-desktop/) | Open the linked folder or file and follow its own README or guide. |
| Alpine diskless boot in RAM | [`rootfs/`](rootfs/) | Open the linked folder or file and follow its own README or guide. |
| House scripts (scripts/) | [`scripts/`](scripts/) | Open the linked folder or file and follow its own README or guide. |
| Author profile | [`site/`](site/) | Open the linked folder or file and follow its own README or guide. |
| Verification and evidence | [`tests/`](tests/) | Open the linked folder or file and follow its own README or guide. |
| Templates and tools | [`tools/`](tools/) | Open the linked folder or file and follow its own README or guide. |

### Real forms, platforms and versions

| Form / platform | Where it is | Honest note |
|---|---|---|
| ISO Debian liviana v0.57-debian | [Release v0.57-debian](https://github.com/iglm/chase-os/releases/tag/v0.57-debian) | Download and notes on the linked releases page. |
| ISO Debian (unico archivo, sin edicion terminal) v0.57-debian | [Release v0.57-debian](https://github.com/iglm/chase-os/releases/tag/v0.57-debian) | Download and notes on the linked releases page. |
| Capa USB (chaseusb.apkovl) | [rootfs/](rootfs/) | Step-by-step detail in the sections above in this README. |
| Kernel Rust experimental | [kernel-rust/](kernel-rust/) | Step-by-step detail in the sections above in this README. |
| Earlier releases (history) | [Releases](https://github.com/iglm/chase-os/releases) | Download and notes on the linked releases page. |

Author: **Lucas Mateo Tabares Franco** · MIT licence · Repository: [`iglm/chase-os`](https://github.com/iglm/chase-os)
