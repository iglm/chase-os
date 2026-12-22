# Third-party notices / Avisos de terceros

Chase/ChaseOS own code: MIT, Copyright (c) 2026 Lucas Mateo Tabares Franco.
Gate and verdicts: docs/licencias-monetizacion.md (ES) /
docs/licensing-monetization.en.md (EN). Reviewed 2026-12-16.

Redistributed or downloaded by Chase at the user's request:
- Qwen2.5-0.5B/1.5B-Instruct GGUF weights — Apache-2.0, Alibaba Cloud /
  Qwen team, via Hugging Face. Qwen2.5-3B is Qwen Research
  (non-commercial) and is NOT recommended or downloaded.
- Tesseract4Android + tessdata_fast spa (APK stable builds) — Apache-2.0.

Connected/used only, never bundled: llama.cpp, Ollama, GPT4All,
LocalAI (MIT); Jan, vLLM (Apache-2.0); LM Studio (proprietary, use
only); GemBridge (MIT, optional external hand); third-party APIs
under their own terms with the user's key.

ChaseOS Alpine route: Alpine Linux packages keep their own licenses
(Linux kernel/BusyBox/apk-tools GPL-2.0, musl MIT, others per package).
The user downloads Alpine from its official source today; any future
preloaded USB sale must ship licenses, notices and the GPL
corresponding-source offer with the medium.

ChaseOS Secure Boot edition (`-secureboot` ISOs, built by
`scripts/build-iso.sh --secure-boot`): signed boot chain from the
official Ubuntu 24.04 LTS archive (archive.ubuntu.com), each package
verified by SHA-256 against the archive index at build time:
- shim-signed (shim 15.8) — BSD-2-Clause, signed by Microsoft UEFI CA.
- grub-efi-amd64-signed (GRUB 2.12) — GPL-3.0-or-later, signed by
  Canonical Ltd.
- linux-image / linux-modules (Ubuntu HWE kernel, e.g. 7.0.0-44) —
  GPL-2.0, kernel and modules signed by Canonical Ltd.
Corresponding source: https://archive.ubuntu.com/ubuntu/ (source
packages shim, grub2-signed/grub2-unsigned, linux-hwe-7.0) and
https://kernel.org. The live userspace remains Alpine Linux diskless
plus Chase (MIT); only the EFI loader, kernel and modules change.

Preloaded in the ChaseOS ISO (2026-12-22 improvement):
- Rustyard CLI static binary — MIT, rustyardorg/rustyard (fork
  iglm/rustyard). Pinned by version and SHA-256 in manifiesto.env,
  downloaded from the upstream release at build time and verified
  before extraction. Searching is free; installing apps with it
  happens only on the owner's confirmation, each app under its
  own license.
- Alpine field packages (wifi/network/graphics firmware and
  drivers, wpa_supplicant, iw, dhcpcd, diagnostics, editors,
  viewers, fonts, Rust alternatives such as ripgrep/eza/helix
  when included): each keeps its own license, listed in
  scripts/base-extra-packages.txt and
  scripts/desktop-extra-packages.txt with SHA-256 pins.
  Main licenses, named: Linux kernel and BusyBox GPL-2.0, musl
  MIT, wpa_supplicant BSD-3-Clause, dhcpcd BSD-2-Clause, iw
  ISC, pciutils/usbutils GPL-2.0-or-later, smartmontools
  GPL-2.0-or-later, e2fsprogs GPL-2.0, dosfstools GPL-3.0,
  exfatprogs GPL-2.0, ntfs-3g GPL-2.0, parted GPL-3.0-or-later,
  gptfdisk GPL-2.0, iproute2 GPL-2.0, iputils BSD, curl
  curl (MIT-like), openssh-client BSD, bind-tools MPL-2.0,
  nano GPL-3.0-or-later, less GPL-3.0-or-later OR BSD-2-Clause,
  tmux ISC, htop GPL-2.0-or-later, file BSD-2-Clause, jq MIT,
  zip/unzip Info-ZIP, kbd GPL-2.0-or-later, musl-locales MIT,
  ripgrep MIT OR Unlicense, eza EUPL-1.2, fd MIT OR Apache-2.0,
  helix MPL-2.0, dust Apache-2.0, sd MIT, mupdf
  AGPL-3.0-or-later, pcmanfm GPL-2.0-or-later, feh MIT,
  mousepad GPL-2.0-or-later, alsa-utils GPL-2.0-or-later,
  font-noto OFL-1.1, bluez GPL-2.0-or-later. Wi-Fi/graphics
  firmware blobs are `custom`: redistributable under each
  vendor's terms as packaged by Alpine, not open source.
  Corresponding source for GPL/AGPL components:
  https://alpinelinux.org (source packages for every pinned
  .apk) and each upstream project; distributing this ISO
  requires honoring those licenses.
- chaseos-diag and chaseos-toon: own code, MIT. TOON format
  (Token-Oriented Object Notation, toon-format/toon) is MIT;
  the implementation here is original Go, standard library only.
