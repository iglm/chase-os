# Manifiesto de artefactos y licencias — ChaseOS

[Español](manifiesto-artefactos.md) · [English](manifiesto-artefactos.en.md)

Fuente única legible por máquina: [`manifiesto.env`](../manifiesto.env)
en la raíz del repo. `scripts/build-iso.sh` lo lee para fijar la
versión de Chase y viaja dentro de la ISO en
`/usr/local/share/chaseos/manifiesto.env`.

- **Fecha del manifiesto:** 2026-12-18
- **Caduca:** 2026-12-25. Pasada esa fecha el manifiesto es obsoleto:
  hay que re-verificar la versión de Chase en su `internal/buildinfo`
  antes de construir. `scripts/build-iso.sh --verificar-manifiesto`
  (solo lectura) lo declara con `AVISO OBSOLETO` y salida 3.
- **Chase fijado para la próxima ISO:** 0.53.1 exacto, sincronizado
  el 2026-12-18 con `internal/buildinfo` del repo Chase.
- **ISO publicada hoy:** trae Chase 0.53.1, la misma versión fijada;
  si algún día difieren, la descargable se declara obsoleta hasta
  reconstruirla y republicarla, sin renombrar una ISO vieja.

- **latest.json generado:** `site/latest.json` sale solo de
  `manifiesto.env` con `scripts/generar-latest.sh` (versión, ISO
  escritorio/terminal con SHA-256 y bytes, APK fijado y nota Secure
  Boot sin asset). La página lee ese archivo; nadie lo edita a mano.
  CI corre `scripts/generar-latest.sh --check` y los tests de
  coherencia: si página o docs nombran otra versión, CI falla el mismo
  día. Tren de release: fijar la versión nueva solo con
  `scripts/pin-chase.sh <versión>` (sube `CHASE_VERSION`, deja la ISO
  publicada anterior declarada obsoleta y regenera `site/latest.json`
  en el mismo paso; el commit del pin lleva `manifiesto.env` y
  `site/latest.json` juntos, nunca uno solo ni `ISO_PUBLICADA` antes
  de que la ISO exista) → tag igual a la versión del manifiesto →
  construir ISO → generar `latest.json` con los SHA reales y subirlo
  como asset → actualizar `manifiesto.env` y regenerar
  `site/latest.json` el mismo día. Si algo falla, no se actualiza
  `latest.json` y la página sigue mostrando la versión anterior
  completa; rollback = volver a apuntarlo a la anterior regenerando
  desde el manifiesto anterior.

| Artefacto | Origen | Versión | SHA-256 | Licencia |
|---|---|---|---|---|
| Chase (binario precargado) | github.com/iglm/chase releases | 0.53.1 exacto | contra SHA256SUMS.txt de la release v0.53.1 antes de usarlo | MIT |
| Alpine Linux standard | dl-cdn.alpinelinux.org | 3.25.1 | fijado en scripts/build-iso.sh | GPL-2.0 y licencias de cada paquete |
| shim firmado | archive.ubuntu.com | Ubuntu 24.04 LTS | contra índice oficial | BSD-2-Clause |
| GRUB firmado | archive.ubuntu.com | Ubuntu 24.04 LTS | contra índice oficial | GPL-3.0-or-later |
| Kernel Ubuntu firmado | archive.ubuntu.com | Ubuntu 24.04 LTS | contra índice oficial | GPL-2.0 |
| Qwen2.5 0.5B/1.5B (descarga a petición) | HuggingFace | según catálogo Chase | verificado al descargar | Apache-2.0 |
| ISO ChaseOS escritorio/terminal (+Secure Boot) | scripts/build-iso.sh | publicada: chaseos-0.53.1-*.iso (escritorio y terminal) | .sha256 junto a cada ISO | MIT (scripts y rootfs propios) |

Secure Boot honesto: la cadena firmada cubre el arranque en vivo;
la instalación a disco todavía no instala la cadena firmada y el
instalador lo declara. Validación QEMU/OVMF y Secure Boot simulado
antes de publicar; hardware real solo cuando Lucas lo pruebe en USB
física. Al distribuir la ISO, gratis o vendida, se ofrece la fuente
correspondiente de los componentes GPL.
