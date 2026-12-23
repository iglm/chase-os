# Changelog

## 0.53 — 2026-12-23

- No restart loop: if Chase exits unconfigured, the console waits
  for your choice in a friendly menu; first boot opens the Spanish
  assistant (local model, 7api/OpenRouter or tools only).
- Chase Desktop identity: Chase wallpaper, green/lime panel, icons
  and launchers, offline welcome explaining RAM session and
  CHASEDATA/ChaseUSB persistence. Chase 0.53 preloaded, QEMU
  UEFI/BIOS green before publishing.

## 0.52 — 2026-12-22

- ChaseOS 0.52 ISO published (desktop 744,488,960 bytes, SHA-256
  `e95930780ac2d921131c168f22503b7441e01877db1bf2637f7bdaa417dbb082`;
  terminal 638,582,784 bytes, SHA-256
  `bb675c44d3e6146ac8bd2c3c6ff89b51500ecda181677b424dc78ec1f04227ea`)
  with Chase 0.52 preloaded, including its Go file module
  `chase archivos`/`chase files` with paged listing, bounded preview,
  read-only ZIP/tar, copy plan/receipt, quarantine, rename preview
  and name search. Manifest, `site/latest.json`, page and docs synced
  to 0.52; QEMU UEFI and BIOS smoke of both ISOs before publishing.
  No glibc RustyFiles AppImage in the Alpine ISO. Not yet tested on
  real hardware.

## 0.49 — 2026-12-22

- ChaseOS 0.49 ISO published (desktop 744,488,960 bytes and
  terminal 638,582,784 bytes, with `.sha256` and `latest.json`)
  with Chase 0.49 preloaded; manifest, `site/latest.json`, page
  and docs synced to 0.49 the same day. Field improvement: real
  Wi-Fi (wpa_supplicant, iw, dhcpcd, laptop firmware),
  diagnostics/rescue/network/editor packages and Rust
  alternatives (ripgrep, eza, fd, helix, dust, sd), desktop with
  mupdf/pcmanfm/feh/mousepad, ALSA, Noto and Bluetooth, own Go
  tools chaseos-diag (goroutines) and chaseos-toon, Rustyard CLI
  preloaded and SHA-256 verified, chase-wifi and
  chase-bienvenida, real-hardware test guide ES/EN and QEMU smoke
  of both ISOs before publishing. Not yet tested on real
  hardware: the first test is the gate; installing beside
  Windows stays blocked until it passes.

## 0.39 — 2026-12-21

- ChaseOS 0.39 ISO published (desktop and terminal, with `.sha256` and `latest.json`) with Chase 0.39 preloaded; manifest, `site/latest.json`, page and docs synced to 0.39 the same day.

## 0.38 — 2026-12-21

- ChaseOS 0.38 ISO published (desktop and terminal, with `.sha256` and `latest.json`) with Chase 0.38 preloaded; manifest, `site/latest.json`, page and docs synced to 0.38 the same day.

## 0.29 — 2026-12-20

- ChaseOS 0.29 ISO published (desktop and terminal, with `.sha256`
  and `latest.json`) with Chase 0.29 preloaded (local data science
  that also claims with no model); `manifiesto.env`,
  `site/latest.json`, page and docs synced to 0.29 the same day.
  Not tested on real hardware.

## 0.28 — 2026-12-20

- ChaseOS 0.28 ISO published (desktop and terminal, with `.sha256`
  and `latest.json`) with Chase 0.28 preloaded (local data science,
  wave 1); `manifiesto.env`, `site/latest.json`, page and docs
  synced to 0.28 the same day. Not tested on real hardware.

## Unreleased — 2026-12-17 (ZIP review)

- ISO and docs already at 0.43.0: `site/latest.json` generated only
  from `manifiesto.env` (`scripts/generar-latest.sh`, CI `--check`),
  page reading it with pinned APK and no Secure Boot asset declared,
  printable USB card ES/EN and the Rust kernel stage 4 issue as an
  ES/EN document.
- Persistence: first screen declares encrypted/unencrypted/RAM,
  optional LUKS with SHA-256-pinned `cryptsetup`, atomic writes with
  sync, boot verification, last-known-good copy with SHA-256,
  `ChaseUSB/` folder only by UUID on removable media (never created
  on an internal disk) and a sync-on-reconnect hook
  (`chase-sync-reconectar` + if-up.d).

## Unreleased — 2026-12-17

- Version synced: `manifiesto.env` (single source, dated 2026-12-17,
  expires 2026-12-24) pins Chase 0.34.0 exact, verified against
  Chase's `internal/buildinfo`; `build-iso.sh` reads it, embeds it in
  the ISO, and `--verificar-manifiesto` warns STALE when expired or
  when the published ISO (0.22.3) is not the pinned version. The
  downloadable ISO is still 0.22.3 until rebuilt: declared stale, not
  renamed.
- Read-only installer preflight: `chase-install preflight
  [junto|todo] [--exportar plan.txt]` emits an exportable key=value
  plan with blockers for Windows hibernation, missing/ambiguous/small
  ESP, ambiguous Windows/CHASEDATA/disk, BitLocker and space; it
  mounts and writes nothing (except the requested plan file).
- CHASEDATA by UUID + manifest, not label alone: the partition is
  adopted only when its UUID matches the `chaseos-manifiesto.env`
  stored on it (created atomically on first adoption of an empty or
  already-Chase partition); ambiguous, cloned, foreign-data or
  UUID-less partitions fall back to a declared RAM session.
  `CHASEDATA_UUID=<uuid>` pins the exact one.

## Unreleased — 2026-12-16

- Bootable ISO with Chase v0.22.3 preloaded (lightweight desktop and
  terminal-only, Alpine 3.25.1 diskless), published at
  chase.lucasmateo.cloud/descargas with a SHA-256 per file. Tested in
  QEMU UEFI/BIOS up to desktop and console; real hardware per model
  pending. The preloaded version is pinned 0.22.3, not the latest Chase.
- Honest, wired documentation: ES/EN README with ISO and Secure Boot,
  plain-language encryption/BitLocker/Secure Boot warnings in the USB
  guide, signed-chain licensing and verified relative links.

- Secure Boot ISO: `scripts/build-iso.sh --secure-boot` (desktop and
  terminal) with the Ubuntu 24.04 LTS signed chain — shim 15.8 signed
  by Microsoft, GRUB 2.12 and kernel 7.0.0-44 signed by Canonical,
  signed modules in the modloop, Alpine userspace unchanged. Born
  from a real "Secure Boot Violation" on Lucas's PC: the regular ISO
  stays unsigned because Alpine publishes no signed artifacts. Tested
  in QEMU/OVMF with Secure Boot and Microsoft keys up to login (both
  editions), plus plain UEFI and BIOS; the regular ISO fails that same
  test (Access Denied) as a negative control. ISOs published next to
  the regular ones at chase.lucasmateo.cloud/descargas. Limit: disk
  installation does not install the signed chain yet.

- Rust kernel stage 3: real `ExitBootServices`, own bump allocator (64 MiB arena, `asignador` command verifies 1 MiB byte by byte), GOP screen with own 5x7 font, direct PS/2 keyboard and serial; QEMU test types commands after the firmware exit. 10,240-byte binary, zero crates. Alpine stays the product.

- Rust kernel stage 2: interactive terminal-only system (`chase>` prompt, ayuda/memoria/eco/version/quien/limpiar/reiniciar/apagar commands), UEFI console input, QEMU test that types commands over serial and requires real answers. No desktop; still on boot services, Alpine stays the product.

- Native track: `kernel-rust/` is born, the seed of a from-scratch operating system in Rust (`no_std`, UEFI x86_64, zero external crates), UEFI + serial console, real memory map, QEMU/OVMF test with marker. The Alpine route stays untouched as the working product.

## 0.1.0 — 2026-12-16

- ChaseOS is born as Chase's sibling repo: USB mini operating system layer separated from the agent.
- Alpine diskless rootfs, CHASEDATA/ChaseUSB persistence, chat/telegram/desktop/scheduler/shell modes.
- Deterministic apkovl build and hardware-free tests.
