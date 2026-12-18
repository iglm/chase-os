# Chase on USB as a mini agent operating system

[Español](guia-usb.md) · [English](usb-guide.en.md)

Author: Lucas Mateo Tabares Franco · MIT license

There are two ways to carry Chase on a USB drive. They are not the same:

| Form | What it does | When to use it |
|---|---|---|
| **Portable USB** (`chase-usb-portable.zip`) | Runs inside an already-booted Windows, Linux or macOS. Double-click the launcher; config and cerebro stay on the USB. | Daily use on known computers. Guide in the Chase repo: https://github.com/iglm/chase/blob/main/docs/usb-portable.md |
| **Mini OS USB** (`chaseusb.apkovl.tar.gz`) | The computer boots from USB into minimal Alpine Linux diskless in RAM and Chase appears on the console as the agent. Nothing is installed on the internal disk. | A machine with no useful OS, rescue work, an agent kiosk, or carrying your Chase to an x86_64 machine and powering it on with him. |

Chase remains Chase: a single Go binary, your Markdown cerebro, local
tools first, a model only when needed, and gates for publishing,
spending, deleting or sending to third parties. Alpine is only the
minimal shell that brings up networking, console and persistence; it
does not turn Chase into a heavy distro or his own kernel.

## What the package contains

Each release includes `chaseusb.apkovl.tar.gz`, an Alpine diskless
overlay (apkovl) with:

- Chase Linux x86_64 at `/usr/local/bin/chase`.
- Console boot: tty1 opens Chase chat; tty2/tty3 remain rescue consoles.
- Wired DHCP networking (`eth0`) at boot.
- Persistence outside RAM: it first looks for a partition labelled
  `CHASEDATA`; otherwise it uses a `ChaseUSB/` folder on the mounted
  boot partition.
- Configuration and cerebro in that persistence:
  `config/chase.env` and `cerebro/`.
- Safe Telegram role by default: chat mode stays `standby`, so it does
  not steal messages from the server Chase. Only explicit `telegram`
  mode becomes the bot's single active poller.

## Prepare the bootable USB

You need a 2 GB or larger USB drive; 8 GB or more if you will store
documents. **Preparing it erases its contents.** Back up first.

1. Download the **standard x86_64** Alpine Linux image from its
   official site and verify its published checksum.
2. Create Alpine's customizable boot medium on a FAT32 partition of
   the USB. The official route is `setup-bootable` from Alpine; you
   can also write the ISO with a bootable-USB tool and then use a
   second persistent partition.
3. Copy `chaseusb.apkovl.tar.gz` from the Chase release to the root of
   the boot partition. The name matters: the mini system's hostname
   is `chaseusb`.
4. Create persistence, one of these two:
   - Recommended: a second partition labelled exactly `CHASEDATA`,
     ext4 if only this system will use it or exFAT if you also want
     to read it from Windows/macOS. The label alone does not identify
     it: on first boot ChaseOS stores `chaseos-manifiesto.env` on it
     with the partition UUID and afterwards adopts it only when that
     UUID matches. With two `CHASEDATA` partitions connected it does
     not guess: it falls back to a declared RAM session unless you pin
     `CHASEDATA_UUID=<uuid>` (see it with `blkid`).
   - Simple: a `ChaseUSB/` folder on the boot partition, with
     `config/` and `cerebro/` subfolders if you want to prepare them.
     The folder gets the same treatment as the partition: it is only
     adopted on removable/USB media with a known UUID and a manifest
     naming that UUID, and it is **never created on an internal disk**
     or on the first writable medium that shows up. With several
     removable media and none verified, ChaseOS falls back to a
     declared RAM session instead of guessing.
5. Boot the computer from USB (UEFI/BIOS boot menu). If the PC says
   "Secure Boot Violation", do not disable anything yet: this
   hand-assembled layer is unsigned, and for those machines there is
   the [`-secureboot` ISO edition](iso-booteable.en.md), which boots
   with Secure Boot enabled. Disabling Secure Boot is a last resort
   and only if you understand the risk on that machine.
6. First boot: Chase opens `setup` on the console and stores config
   on the USB. Choose provider/model and, if you want, Telegram with
   your own bot. Never paste keys into chats or repos.

## Boot modes

The `chase-usb-mode.txt` file in persistence selects the mode. If it
does not exist, it is created with `chat`.

| Mode | Result |
|---|---|
| `chat` | Main console with Chase. Telegram on standby. |
| `telegram` | Chase polls the bot as the single active instance. Use it only if the server/PC is not polling the same bot. |
| `desktop` | Chase local interface. On a console without a browser it may not open a window; chat is the reliable mini-OS route. |
| `scheduler` | Safe task scheduler only. |
| `shell` | Rescue console for maintenance. |

To change it, edit that file from another computer or the rescue
console and reboot.

## Update without losing memory

Download the new `chaseusb.apkovl.tar.gz`, replace the previous one
on the boot partition and keep `CHASEDATA` or `ChaseUSB/`. Your
configuration, cerebro, ledger and mode remain intact. Always verify
the SHA-256 published in the release.

## Plain-language warnings, before you start

- **Persistence is not encrypted.** `CHASEDATA`/`ChaseUSB` stores your
  configuration and keys in plain text: if you lose the stick, whoever
  finds it can read them. Guard it like a house key, keep an encrypted
  backup elsewhere and, if it is lost, revoke the Telegram token and
  rotate your API keys that same day.
- **BitLocker (Windows):** if your Windows uses BitLocker and you one
  day install alongside it, keep your recovery key at hand before
  touching partitions or boot order, because Windows may ask for it.
  ChaseOS never asks for or stores it. Trying live from USB touches
  neither your disk nor your BitLocker.
- **Secure Boot:** the PC lock that only boots signed systems. The
  regular ChaseOS ISO is unsigned and that lock rejects it; the
  `-secureboot` edition carries the standard signed chain and passes
  without disabling anything. If your PC still blocks it, note the
  brand, model and exact message before changing settings.
- **Power cuts:** if power dies while writing to the stick,
  persistence can be left half-written. Shut down from the menu when
  you can and keep the encrypted backup.

## Optional LUKS encryption, dirty shutdown and sync

- **First screen:** at boot, ChaseOS declares on screen whether
  persistence is encrypted, unencrypted or in RAM. Unencrypted,
  whoever holds the stick reads brain and keys: treat it as a key.
- **Optional LUKS:** the ISO ships `cryptsetup` pinned by SHA-256
  (`scripts/base-packages.txt`). If you prepare the `CHASEDATA`
  partition as LUKS on another Linux (formatting it erases its
  contents: back up first, and do not lose the passphrase, because
  without it there is no access), ChaseOS asks for the passphrase on
  the console at boot, opens the volume and verifies the inner UUID
  with the same manifest. Nothing is formatted or encrypted by itself,
  and without a console for the passphrase it falls back to declared
  RAM. Inside the volume create a filesystem (ext4 recommended) and
  let the first boot adopt it and write the manifest.
- **Dirty shutdown:** markers and manifest are written atomically with
  file and directory sync; at boot persistence is verified, an
  unclean previous session is declared, and a last-known-good copy of
  `config/` + `cerebro/` with SHA-256 hashes (`.ultima-buena/`) is
  kept, never overwritten by an unverified state. When Chase exits,
  sync runs and the clean shutdown is marked. Still, shut down from
  the menu when you can.
- **Sync on reconnect:** ChaseOS invents no server. If you leave your
  own executable at `config/chase-sync-hook` inside persistence (the
  one that uploads offline-queued work to your destination), the
  `chase-sync-reconectar` hook runs it when the network returns
  (`/etc/network/if-up.d/chase-sync`), at boot with network, and
  manually, with a lock, a time limit, a log at
  `config/chase-sync.log` and sync at the end. Without a declared hook
  nothing runs by itself; the hook must be idempotent so retries do
  not duplicate.

## Honest limits

- Today it is **x86_64** (Intel/AMD PC). ARM, Raspberry Pi and Apple
  Silicon booting from USB are outside this package.
- Wired networking is the reliable route. Wi-Fi depends on the chip,
  firmware and `wpa_supplicant` configuration; it is not promised on
  every laptop.
- There is no autorun on plug-in under Windows/macOS/Linux: operating
  systems block that for security. Portable form requires opening the
  launcher; mini-OS form requires booting from USB.
- The USB contains keys in `config/chase.env`. Treat it as a key:
  encrypted backup, do not share it and, if lost, revoke the Telegram
  token and rotate API keys. FAT32/exFAT do not provide real Unix permissions.
- The internal disk is not touched by default. Chase's local hands
  still ask for confirmation for consequential actions.

## Verification of this layer

The layer is tested without hardware by `tests/test-usb-os.sh`:
chat mode on `standby`, telegram mode on `active`, simulated
persistence and apkovl contents. The remaining test before promising
it on a specific machine is booting a real USB on that machine and
confirming networking, console and persistence after reboot.

## First boot: local model or API key?

No API key is required. On first boot Chase checks the RAM of the
PC the USB is plugged into and offers, in plain language, to
download the best tested local model for that machine (2 GB →
Qwen2.5 0.5B, 4 GB → 1.5B, 8 GB+ → 1.5B (3B excluded: non-commercial license)) to work offline at no
per-use cost, or to paste your API key if you have one. Model and
config stay on the USB. See `chase modelo-local` in `iglm/chase`.
