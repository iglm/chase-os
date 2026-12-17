# Manifiesto de artefactos y licencias — ChaseOS

[Español](manifiesto-artefactos.md) · [English](manifiesto-artefactos.en.md)

Fuente única legible por máquina: [`manifiesto.env`](../manifiesto.env)
en la raíz del repo. `scripts/build-iso.sh` lo lee para fijar la
versión de Chase y viaja dentro de la ISO en
`/usr/local/share/chaseos/manifiesto.env`.

- **Fecha del manifiesto:** 2026-12-17
- **Caduca:** 2026-12-24. Pasada esa fecha el manifiesto es obsoleto:
  hay que re-verificar la versión de Chase en su `internal/buildinfo`
  antes de construir. `scripts/build-iso.sh --verificar-manifiesto`
  (solo lectura) lo declara con `AVISO OBSOLETO` y salida 3.
- **Chase fijado para la próxima ISO:** 0.37.0 exacto, sincronizado
  el 2026-12-17 con `internal/buildinfo` del repo Chase.
- **Commit exacto:** `5364cf09923323513607212e1b3331ac2e6c2a8a` (tanda 2 cableada:
  desktopbackend/nucleo en el binario y desktop, solo Linux en
  esta etapa). Si la release v0.37.0 aun no publica
  tarball+SHA256SUMS, `build-iso.sh` falla en voz alta: nunca cae
  a 0.36.0 ni renombra la ISO 0.22.3 como nueva.
- **ISO publicada hoy:** trae Chase 0.22.3. ⚠️ **OBSOLETA** frente a
  0.37.0: la descargable no es la versión actual hasta reconstruir y
  republicar la ISO; no se renombra una ISO vieja como si fuera nueva.

| Artefacto | Origen | Versión | SHA-256 | Licencia |
|---|---|---|---|---|
| Chase (binario precargado) | github.com/iglm/chase releases | 0.37.0 exacto | contra SHA256SUMS.txt de la release v0.37.0 antes de usarlo | MIT |
| Alpine Linux standard | dl-cdn.alpinelinux.org | 3.25.1 | fijado en scripts/build-iso.sh | GPL-2.0 y licencias de cada paquete |
| shim firmado | archive.ubuntu.com | Ubuntu 24.04 LTS | contra índice oficial | BSD-2-Clause |
| GRUB firmado | archive.ubuntu.com | Ubuntu 24.04 LTS | contra índice oficial | GPL-3.0-or-later |
| Kernel Ubuntu firmado | archive.ubuntu.com | Ubuntu 24.04 LTS | contra índice oficial | GPL-2.0 |
| Qwen2.5 0.5B/1.5B (descarga a petición) | HuggingFace | según catálogo Chase | verificado al descargar | Apache-2.0 |
| ISO ChaseOS escritorio/terminal (+Secure Boot) | scripts/build-iso.sh | próxima: chaseos-0.37.0-*.iso · publicada: chaseos-0.22.3-*.iso (obsoleta) | .sha256 junto a cada ISO | MIT (scripts y rootfs propios) |

Secure Boot honesto: la cadena firmada cubre el arranque en vivo;
la instalación a disco todavía no instala la cadena firmada y el
instalador lo declara. Validación QEMU/OVMF y Secure Boot simulado
antes de publicar; hardware real solo cuando Lucas lo pruebe en USB
física. Al distribuir la ISO, gratis o vendida, se ofrece la fuente
correspondiente de los componentes GPL.
