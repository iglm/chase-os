# ChaseOS bootable ISO — write it to USB, try it live, install it

[Español](iso-booteable.md) · [English](iso-booteable.en.md)

Author: Lucas Mateo Tabares Franco · MIT License · 2026-12-16

> ✅ **Published ISO current (2026-12-18):** the files below carry
> Chase v0.57 preloaded and match `manifiesto.env` (expires 2026-12-30); the standalone agent is at Chase v0.58, stated plainly, in
> the [ChaseOS v0.57-debian release](https://github.com/iglm/chase-os/releases/tag/v0.57-debian).
> Built and published by CI; real-hardware testing is still pending.
> The `-secureboot` variant is built locally with `--secure-boot` and
> is not an asset of this release.

The ChaseOS ISO is **the installer you plug in**: write it to a USB
stick, boot the computer from that stick, and ChaseOS comes up running
in live mode, without touching the internal disk. From there you
decide: keep trying it, install alongside Windows, or install taking
the whole disk. It is the same experience as the [USB guide](usb-guide.en.md)
and the [live and installer](live-and-installer.en.md) docs, but in a
single ready-to-write file, with no hand-assembled USB.

| File | What it is |
|---|---|
| `chaseos-0.57-debian-x86_64.iso` | **Lightweight Puppy-style Debian ISO** (the only recommended one, 1,692,086,272 bytes): boots live into Spanish Xfce with Chase v0.57 visible, Latin American keyboard, graphical WiFi and Go preinstalled, no preloaded model and no LibreOffice; there is no terminal-only edition in this release |
| `*.iso.sha256` | SHA-256 fingerprint of each ISO to verify the download arrived intact |

Both boot via UEFI and BIOS (64-bit Intel/AMD PCs), Alpine Linux
3.25.1 diskless base + Chase v0.57. If your PC shows "Secure Boot
Violation" with the regular ISO, build the `-secureboot` variant
locally (section 6; it is not part of the v0.52 release): it carries
the standard signed Linux chain (Microsoft-signed shim, Canonical-
signed GRUB and kernel) and boots with Secure Boot enabled, without
disabling anything or registering keys by hand. The system you see is
still ChaseOS on Alpine; only the loader and kernel change. **Honest RAM:** lightweight desktop from 2 GB (4 GB recommended if you also download a local
model); terminal-only from 1 GB.

You need a USB stick of **2 GB or more** (8 GB or more if you will also
keep your persistence on the same stick). **Writing the ISO erases the
whole stick**: back up anything on it first.

## 1. Verify the download (SHA-256)

Before writing, check the file is exactly the published one:

- **Windows (PowerShell):**
  `Get-FileHash .\chaseos-0.57-debian-x86_64.iso -Algorithm SHA256`
- **Linux:** `sha256sum -c chaseos-0.57-debian-x86_64.iso.sha256`
- **macOS:** `shasum -a 256 chaseos-0.57-debian-x86_64.iso`

The result must match the `.sha256` published next to the ISO,
character for character. If it does not match, do not write it:
download again.

## 2. Write the ISO to the USB stick

### Windows — Rufus (recommended) or balenaEtcher

1. Open [Rufus](https://rufus.ie) (no installation needed) or
   [balenaEtcher](https://etcher.balena.io).
2. Pick the right USB stick — double-check the letter and size,
   because it gets fully erased.
3. Select `chaseos-0.57-debian-x86_64.iso`. If Rufus asks for a mode,
   choose **DD mode** (disk image): that is the tested mode for this
   hybrid ISO. In balenaEtcher there is nothing to choose.
4. Write it and wait for it to finish and verify.

### Linux — dd or Ventoy

With `dd` (replace `/dev/sdX` with your stick, check it with `lsblk`):

```sh
sudo dd if=chaseos-0.57-debian-x86_64.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

Or with [Ventoy](https://www.ventoy.net): install Ventoy on the stick
once, then just copy the `.iso` file onto the Ventoy partition; at
boot you pick ChaseOS from the menu. Ventoy also lets you keep other
files on the same stick.

### macOS — balenaEtcher or dd

Use balenaEtcher as on Windows, or from a terminal: `diskutil list` to
identify the stick (for example `/dev/disk4`),
`diskutil unmountDisk /dev/disk4`, then
`sudo dd if=chaseos-0.57-debian-x86_64.iso of=/dev/rdisk4 bs=4m`.

## 3. Boot from USB and try it live

1. Shut the computer down, plug in the stick, and power on opening the
   manufacturer's boot menu (usually `F12`, `F8`, `Esc` or `F2`
   depending on the brand; pick the **UEFI** entry for your stick if
   two entries appear).
2. You will see the boot menu with two options: **"ChaseOS live –
   escritorio liviano"** (lightweight desktop, the default, boots by
   itself in 5 seconds) and **"ChaseOS live – solo terminal"**
   (terminal only).
3. ChaseOS loads into RAM (Alpine diskless). **The internal disk and
   Windows are not touched.** On the lightweight desktop (Xorg +
   Openbox + tint2 panel, no heavy environment) Chase is already open
   two ways: the **Chase Desktop** interface in the lightweight
   browser (NetSurf, served only on `127.0.0.1:8765` inside your
   machine) and a terminal with the Chase chat. Right-clicking the
   desktop gives the ChaseOS menu: Chase, Chase Desktop, **Instalar
   ChaseOS** (install) and a rescue terminal.
4. First time: Chase offers to download a local model sized to the
   machine's RAM (offline, no per-use cost) or to paste your API key.
   Never paste keys into chats or repos; they are stored on your stick.

**Persistence.** Your configuration and brain live outside RAM: on a
partition labelled `CHASEDATA` if one exists, or in a writable
`ChaseUSB/` folder. If you wrote the stick with `dd`/Rufus DD mode, it
is a read-only image: the live session runs in RAM and **is lost at
power-off** (ChaseOS tells you so on screen). For persistence on the
same stick, afterwards create an extra partition labelled `CHASEDATA`
in the free space (ext4, or exFAT if you want to read it from
Windows/macOS), or use Ventoy plus a second stick/`CHASEDATA`
partition. Treat it as a key: your secrets live there in
`config/chase.env`.

Back to the console: in the desktop menu, **"Salir del escritorio"**
(exit desktop) drops you to the Chase console; `Ctrl+Alt+F2` opens the
`tty2` rescue console without closing the desktop (`Ctrl+Alt+F1`
returns). `tty3` and the `ttyS0` serial port are also rescue/
diagnostic consoles. If the desktop cannot start on a machine,
ChaseOS falls back to the Chase console by itself instead of a dead
screen, and the boot menu's terminal-only option is always there.
Wired networking via DHCP comes up by itself; Wi-Fi depends on the
chip and its firmware (see limits). Latin American keyboard layout by
default.

## 4. Install: the three options

From the desktop, right-click → **Instalar ChaseOS** (opens
`chase-install` in a terminal; same contract as the **Instalar
ChaseOS** button in `chase desktop`). Or from any console:

```sh
chase-install
```

By default it **only detects and shows the verified plan; it writes
nothing**. The three options are the standing contract:

1. **Try without installing.** Keep running live from USB. Nothing is
   written to disk.
2. **Install alongside Windows (dual boot).** Windows stays intact and
   at power-on you choose Windows or ChaseOS. It only installs into
   **unallocated** free space of 16 GB or more; ChaseOS **never shrinks
   the Windows partition by itself**. If there is no free space, shrink
   the volume from Windows itself (Disk Management), reboot Windows
   once, and boot the USB again. If you use BitLocker, keep your
   recovery key at hand: ChaseOS never asks for or stores it.
3. **Install taking the whole disk.** For old dedicated PCs: erases the
   chosen disk, with an explicit typed confirmation.

Safety brakes: backup first, plan before writing, and real writing
requires root, explicit activation and a typed confirmation phrase.
**Writing alongside Windows stays locked until it is tested on real
hardware with a backup**; in this ISO the installer detects, plans and
explains, and declares that limit instead of promising the untested.

## 5. Honest limits

- **Tested in QEMU** (UEFI/OVMF and BIOS) up to the lightweight
  desktop with Chase visible, and up to the console in the terminal
  edition; **real hardware pending**: each laptop may vary in boot,
  GPU, networking and power. The first test on a given machine is
  booting the stick and confirming desktop, network and persistence
  across a reboot. The desktop runs without GL acceleration
  (modesetting driver with acceleration off, fbdev/vesa fallback):
  enough for Chase, not for heavy video or games.
- **Lightweight browser:** NetSurf is very light but its JavaScript is
  partial; if any part of the Chase Desktop interface does not respond
  in it, the Chase chat in the desktop terminal is the complete,
  reliable route, and `chase desktop` keeps serving on
  `127.0.0.1:8765` for any browser you install.
- **Secure Boot:** the regular ISO is unsigned (Alpine publishes no
  signed shim/GRUB/kernel) and a PC with Secure Boot enabled rejects
  it with "Secure Boot Violation". For those machines, build the
  `-secureboot` variant locally (not an asset of the v0.04
  release): Ubuntu 24.04 LTS signed chain
  (shim-signed 1.58+15.8-0ubuntu1 signed by Microsoft UEFI CA 2011,
  grub-efi-amd64-signed 1.202.5+2.12-1ubuntu7.3 and kernel
  7.0.0-44-generic signed by Canonical), tested in QEMU/OVMF with
  Secure Boot and Microsoft keys up to login in both editions, plus
  plain UEFI and BIOS. **Honest limit:** this covers live USB boot;
  disk installation does not install this signed chain yet, so the
  installed system does not promise Secure Boot booting yet. Real
  hardware testing per model is still pending.
- **Wi-Fi, chip by chip:** wired networking is the reliable route.
  Wi-Fi depends on the chip, on the firmware Alpine ships, and on
  configuring `wpa_supplicant`; it is not promised on any laptop.
- **x86_64 only** (Intel/AMD). ARM, Raspberry Pi and Apple Silicon
  booting from USB are out of scope for this ISO.
- Without `CHASEDATA` persistence, the live session is temporary in RAM.
- **Licenses:** ChaseOS is MIT (author: Lucas Mateo Tabares Franco).
  The base is the official Alpine Linux ISO with its packages
  unmodified (Linux kernel and BusyBox GPL-2.0, musl MIT, others per
  package); only the `chaseusb.apkovl.tar.gz` layer and the boot menu
  were added. Distributing the ISO requires honoring those licenses:
  notices and a corresponding-source offer (Alpine:
  https://alpinelinux.org).

## 6. Build the ISO from source

```sh
scripts/build-iso.sh                       # lightweight desktop edition
scripts/build-iso.sh --edition terminal    # terminal-only edition
scripts/build-iso.sh --secure-boot         # desktop with Secure Boot
scripts/build-iso.sh --edition terminal --secure-boot
scripts/build-iso.sh --test-qemu chaseos-0.57-debian-x86_64.iso
scripts/build-iso.sh --test-qemu-secureboot chaseos-0.57-debian-secureboot-x86_64.iso
```

The script reads the manifest (Debian base, Chase v0.58 pin; published ISO ships Chase v0.57) from
`manifiesto.env` (single source with date and expiry), pins them by
version and SHA-256, and rebuilds the apkovl from `rootfs/` (including
`chase-install`) with the verified Chase binary from the release; the
desktop edition adds the pinned Alpine packages in
`scripts/desktop-packages.txt` and the `rootfs-desktop/` layer
(Openbox session). It produces a BIOS+UEFI hybrid ISO with `xorriso`,
mirroring Alpine's own official ISO.
