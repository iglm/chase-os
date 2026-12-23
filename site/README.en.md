# chase.lucasmateo.cloud site

[Español](README.md) · [English](README.en.md)

Public showcase for Chase and ChaseOS: what it is, installers,
repos, operating-system installers, videos and donations. A single
static `index.html`, no build step: served as-is by any file server
(in production, nginx behind Traefik with Let's Encrypt TLS on
Lucas's server).

Author: Lucas Mateo Tabares Franco · MIT license ·
[lucasmateo.cloud](https://lucasmateo.cloud/)

Download links are direct and versioned, never
`releases/latest/download/...`: the complete Chase v0.54 (all 21
files, with sizes) from `github.com/iglm/chase/releases/tag/v0.54`
and ChaseOS v0.52 separately (desktop and terminal ISOs with their
SHA-256 files, shipping Chase v0.52 preloaded) from
`github.com/iglm/chase-os/releases/tag/v0.52`. The full
Chase/ChaseOS table (ISO, USB layer `chaseusb.apkovl.tar.gz`,
portable USB, Alpine + overlay + `CHASEDATA` guide, `chase-install`
without shrinking Windows, `chase-semaforo` traffic light, this
showcase and `scripts/build-overlay.sh`) is shown without cutting
any rows. `latest.json` is generated from `manifiesto.env` by
`scripts/generar-latest.sh`; nobody edits it by hand.
