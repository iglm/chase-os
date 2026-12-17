# Manifiesto de artefactos y licencias — ChaseOS

[Español](manifiesto-artefactos.md) · [English](manifiesto-artefactos.en.md)

| Artefacto | Origen | Versión | SHA-256 | Licencia |
|---|---|---|---|---|
| Chase (binario precargado) | github.com/iglm/chase releases | 0.28.0 exacto | contra SHA256SUMS.txt de la release v0.28.0 antes de usarlo | MIT |
| Alpine Linux standard | dl-cdn.alpinelinux.org | 3.25.1 | fijado en scripts/build-iso.sh | GPL-2.0 y licencias de cada paquete |
| shim firmado | archive.ubuntu.com | Ubuntu 24.04 LTS | contra índice oficial | BSD-2-Clause |
| GRUB firmado | archive.ubuntu.com | Ubuntu 24.04 LTS | contra índice oficial | GPL-3.0-or-later |
| Kernel Ubuntu firmado | archive.ubuntu.com | Ubuntu 24.04 LTS | contra índice oficial | GPL-2.0 |
| Qwen2.5 0.5B/1.5B (descarga a petición) | HuggingFace | según catálogo Chase | verificado al descargar | Apache-2.0 |
| ISO ChaseOS escritorio/terminal (+Secure Boot) | scripts/build-iso.sh | chaseos-0.28.0-*.iso | .sha256 junto a cada ISO | MIT (scripts y rootfs propios) |

Secure Boot honesto: la cadena firmada cubre el arranque en vivo;
la instalación a disco todavía no instala la cadena firmada y el
instalador lo declara. Validación QEMU/OVMF y Secure Boot simulado
antes de publicar; hardware real solo cuando Lucas lo pruebe en USB
física. Al distribuir la ISO, gratis o vendida, se ofrece la fuente
correspondiente de los componentes GPL.
