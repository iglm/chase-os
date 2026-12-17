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
