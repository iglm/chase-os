# Perfiles de paquetes ChaseOS: Lite, Dev y Oficina

Autor: Lucas Mateo Tabares Franco · Licencia MIT · M-398, 2026-12-23

La ISO vigente se construye con la lista completa
`config/package-lists/chaseos.list.chroot` (81 paquetes).
Estas tres listas separan esa misma lista sin perder ni duplicar
ningún paquete (CI lo comprueba: Lite + Dev + Oficina = lista
completa, sin solapes):

| Perfil | Paquetes | Qué trae |
| --- | ---: | --- |
| Lite | 63 | Escritorio Xfce en español, Chase, WiFi, firmware, Calamares y accesibilidad. Sin compiladores ni impresora/escáner: es la base liviana con meta de ISO menor de 1 GB, todavía sin medir en una construcción real. |
| Dev | 7 | `git`, `golang-go`, `gcc`, `g++`, `make`, `pkg-config`, `libc6-dev`. Se suma a Lite para compilar en el equipo. |
| Oficina | 11 | CUPS y controladores de impresora, SANE/escáner, `system-config-printer`, `avahi-daemon` e `ipp-usb`. Se suma a Lite para imprimir y escanear. |

## Por qué no viven en `config/package-lists/`

live-build incluye **toda** lista `*.list.chroot` de esa carpeta en
la ISO. Si Lite, Dev y Oficina vivieran allí junto a la lista
completa, la ISO no cambiaría de contenido y la separación sería
decorativa. Aquí quedan listas para construir sin tocar la ISO
vigente que se redespliega en paralelo.

## Construir un perfil (cuando Lucas lo ordene)

Para Lite: reemplazar temporalmente el contenido de
`config/package-lists/chaseos.list.chroot` por
`chaseos-lite.list.chroot`. Para Lite+Dev o Lite+Oficina: sumar el
archivo del perfil como lista adicional en `config/package-lists/`.

Antes de publicar una ISO Lite hay que ajustar, en el mismo cambio,
lo que hoy supone la lista completa: el hook de construcción prueba
`go`/`gcc`/`git` y habilita `cups`, el marcador `chaseos-listo`
reporta la versión de Go, y las aserciones de la release exigen
binarios de impresión y escáner. Sin ese ajuste la construcción
Lite fallaría, y debe fallar en voz alta, no publicar a medias.
