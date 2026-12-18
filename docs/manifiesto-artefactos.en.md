# Artifact and license manifest — ChaseOS

[Español](manifiesto-artefactos.md) · [English](manifiesto-artefactos.en.md)

Single machine-readable source: [`manifiesto.env`](../manifiesto.env)
at the repo root. `scripts/build-iso.sh` reads it to pin the Chase
version, and it ships inside the ISO at
`/usr/local/share/chaseos/manifiesto.env`.

- **Manifest date:** 2026-12-18
- **Expires:** 2026-12-25. After that date the manifest is stale:
  re-verify the Chase version in its `internal/buildinfo` before
  building. `scripts/build-iso.sh --verificar-manifiesto` (read-only)
  declares it with `AVISO OBSOLETO` and exit 3.
- **Chase pinned for the next ISO:** 0.53.1 exact, synced on
  2026-12-18 with the Chase repo's `internal/buildinfo`.
- **ISO published today:** carries Chase 0.53.1, the same pinned
  version; if they ever differ, the downloadable ISO is declared
  stale until rebuilt and republished, never renamed as new.

- **Generated latest.json:** `site/latest.json` comes only from
  `manifiesto.env` via `scripts/generar-latest.sh` (version, desktop
  and terminal ISO with SHA-256 and bytes, pinned APK and the
  no-Secure-Boot-asset note). The page reads that file; nobody edits it
  by hand. CI runs `scripts/generar-latest.sh --check` plus the
  coherence tests: if the page or docs name another version, CI fails
  that same day. Release train: pin the new version only with
  `scripts/pin-chase.sh <version>` (it bumps `CHASE_VERSION`, leaves
  the previously published ISO declared stale and regenerates
  `site/latest.json` in the same step; the pin commit carries
  `manifiesto.env` and `site/latest.json` together, never one alone
  and never `ISO_PUBLICADA` before the ISO exists) → tag equal to the
  manifest version → build ISOs → generate `latest.json` with the
  real hashes and upload it as an asset → update `manifiesto.env` and
  regenerate `site/latest.json` the same day. If anything fails,
  `latest.json` is not updated and the page keeps showing the previous complete
  version; rollback means pointing it back by regenerating from the
  previous manifest.

| Artifact | Origin | Version | SHA-256 | License |
|---|---|---|---|---|
| Chase (preloaded binary) | github.com/iglm/chase releases | 0.53.1 exact | against the v0.53.1 release SHA256SUMS.txt before use | MIT |
| Alpine Linux standard | dl-cdn.alpinelinux.org | 3.25.1 | pinned in scripts/build-iso.sh | GPL-2.0 and per-package licenses |
| Signed shim | archive.ubuntu.com | Ubuntu 24.04 LTS | against official index | BSD-2-Clause |
| Signed GRUB | archive.ubuntu.com | Ubuntu 24.04 LTS | against official index | GPL-3.0-or-later |
| Signed Ubuntu kernel | archive.ubuntu.com | Ubuntu 24.04 LTS | against official index | GPL-2.0 |
| Qwen2.5 0.5B/1.5B (on-request download) | HuggingFace | per Chase catalog | verified on download | Apache-2.0 |
| ChaseOS desktop/terminal ISO (+Secure Boot) | scripts/build-iso.sh | published: chaseos-0.53.1-*.iso (desktop and terminal) | .sha256 beside each ISO | MIT (own scripts and rootfs) |

Honest Secure Boot: the signed chain covers live boot; disk install
does not yet install the signed chain and the installer says so.
QEMU/OVMF validation with simulated Secure Boot before publishing;
real hardware only when Lucas tests it on a physical USB. When
distributing the ISO, free or sold, corresponding source for GPL
components is offered.
