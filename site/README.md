# Sitio chase.lucasmateo.cloud

[Español](README.md) · [English](README.en.md)

Vitrina pública de Chase y ChaseOS: qué es, instaladores,
repos, instaladores del sistema operativo, videos y donaciones. Es un solo
`index.html` estático, sin build: se sirve tal cual con cualquier
servidor de archivos (en producción, nginx detrás de Traefik con
TLS de Let's Encrypt en el servidor de Lucas).

Autor: Lucas Mateo Tabares Franco · Licencia MIT ·
[lucasmateo.cloud](https://lucasmateo.cloud/)

Los enlaces de descarga son directos y versionados, nunca
`releases/latest/download/...`: Chase v0.54 completo (sus 21
archivos, con tamaños) desde `github.com/iglm/chase/releases/tag/v0.54`
y ChaseOS v0.52 aparte (ISO escritorio y terminal con sus SHA-256,
que trae Chase v0.52 precargado) desde
`github.com/iglm/chase-os/releases/tag/v0.52`. La tabla completa
Chase/ChaseOS (ISO, capa USB `chaseusb.apkovl.tar.gz`, USB portable,
guía Alpine + overlay + `CHASEDATA`, `chase-install` sin encoger
Windows, semáforo `chase-semaforo`, esta vitrina y
`scripts/build-overlay.sh`) va visible sin recortar filas.
Páginas hermanas: `seguridad.html`, `legal.html` y `hardware.html`
(M-398), con CSP en cada página y el fragmento de encabezados
defensivos para nginx en `headers-seguridad.nginx.conf` (se incluye
en el `server { }` de producción; sin aplicarlo allí, los
encabezados de servidor no cambian). `latest.json` se genera desde `manifiesto.env` con
`scripts/generar-latest.sh`; nadie lo edita a mano.
