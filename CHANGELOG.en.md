# Changelog

## Unreleased — 2026-12-17

- Version synced: `manifiesto.env` (single source, dated 2026-12-17,
  expires 2026-12-24) pins Chase 0.37.0 exact, verified against
  Chase's `internal/buildinfo`; `build-iso.sh` reads it, embeds it in
  the ISO, and `--verificar-manifiesto` warns STALE when expired or
  when the published ISO (0.22.3) is not the pinned version. The
  downloadable ISO is still 0.22.3 until rebuilt: declared stale, not
  renamed. Exact pin to Chase 0.37.0 tanda 2, commit
  `5364cf09923323513607212e1b3331ac2e6c2a8a` in `CHASE_COMMIT_SHA`;
  `--verificar-manifiesto` emits it and the builder requires it
  (40 hex) and fails loudly if the v0.37.0 release has not
  published tarball+SHA256SUMS yet, without falling back to 0.36.0.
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
