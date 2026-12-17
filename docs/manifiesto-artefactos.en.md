# Artifact and license manifest — ChaseOS

[Español](manifiesto-artefactos.md) · [English](manifiesto-artefactos.en.md)

Single machine-readable source: [`manifiesto.env`](../manifiesto.env)
at the repo root. `scripts/build-iso.sh` reads it to pin the Chase
version, and it ships inside the ISO at
`/usr/local/share/chaseos/manifiesto.env`.

- **Manifest date:** 2026-12-17
- **Expires:** 2026-12-24. After that date the manifest is stale:
  re-verify the Chase version in its `internal/buildinfo` before
  building. `scripts/build-iso.sh --verificar-manifiesto` (read-only)
  declares it with `AVISO OBSOLETO` and exit 3.
- **Chase pinned for the next ISO:** 0.34.0 exact, synced on
  2026-12-17 with the Chase repo's `internal/buildinfo`.
- **ISO published today:** carries Chase 0.22.3. ⚠️ **STALE** against
  0.34.0: the downloadable ISO is not the current version until it is
  rebuilt and republished; an old ISO is never renamed as new.

| Artifact | Origin | Version | SHA-256 | License |
|---|---|---|---|---|
| Chase (preloaded binary) | github.com/iglm/chase releases | 0.34.0 exact | against the v0.34.0 release SHA256SUMS.txt before use | MIT |
| Alpine Linux standard | dl-cdn.alpinelinux.org | 3.25.1 | pinned in scripts/build-iso.sh | GPL-2.0 and per-package licenses |
| Signed shim | archive.ubuntu.com | Ubuntu 24.04 LTS | against official index | BSD-2-Clause |
| Signed GRUB | archive.ubuntu.com | Ubuntu 24.04 LTS | against official index | GPL-3.0-or-later |
| Signed Ubuntu kernel | archive.ubuntu.com | Ubuntu 24.04 LTS | against official index | GPL-2.0 |
| Qwen2.5 0.5B/1.5B (on-request download) | HuggingFace | per Chase catalog | verified on download | Apache-2.0 |
| ChaseOS desktop/terminal ISO (+Secure Boot) | scripts/build-iso.sh | next: chaseos-0.34.0-*.iso · published: chaseos-0.22.3-*.iso (stale) | .sha256 beside each ISO | MIT (own scripts and rootfs) |

Honest Secure Boot: the signed chain covers live boot; disk install
does not yet install the signed chain and the installer says so.
QEMU/OVMF validation with simulated Secure Boot before publishing;
real hardware only when Lucas tests it on a physical USB. When
distributing the ISO, free or sold, corresponding source for GPL
components is offered.
