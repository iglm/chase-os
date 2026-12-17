# Artifact and license manifest — ChaseOS

[Español](manifiesto-artefactos.md) · [English](manifiesto-artefactos.en.md)

| Artifact | Origin | Version | SHA-256 | License |
|---|---|---|---|---|
| Chase (preloaded binary) | github.com/iglm/chase releases | 0.28.0 exact | against the v0.28.0 release SHA256SUMS.txt before use | MIT |
| Alpine Linux standard | dl-cdn.alpinelinux.org | 3.25.1 | pinned in scripts/build-iso.sh | GPL-2.0 and per-package licenses |
| Signed shim | archive.ubuntu.com | Ubuntu 24.04 LTS | against official index | BSD-2-Clause |
| Signed GRUB | archive.ubuntu.com | Ubuntu 24.04 LTS | against official index | GPL-3.0-or-later |
| Signed Ubuntu kernel | archive.ubuntu.com | Ubuntu 24.04 LTS | against official index | GPL-2.0 |
| Qwen2.5 0.5B/1.5B (on-request download) | HuggingFace | per Chase catalog | verified on download | Apache-2.0 |
| ChaseOS desktop/terminal ISO (+Secure Boot) | scripts/build-iso.sh | chaseos-0.28.0-*.iso | .sha256 beside each ISO | MIT (own scripts and rootfs) |

Honest Secure Boot: the signed chain covers live boot; disk install
does not yet install the signed chain and the installer says so.
QEMU/OVMF validation with simulated Secure Boot before publishing;
real hardware only when Lucas tests it on a physical USB. When
distributing the ISO, free or sold, corresponding source for GPL
components is offered.
