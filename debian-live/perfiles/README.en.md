# ChaseOS package profiles: Lite, Dev and Office

Author: Lucas Mateo Tabares Franco · MIT License · M-398, 2026-12-23

The current ISO is built from the full list
`config/package-lists/chaseos.list.chroot` (81 packages).
These three lists split that same list with no package lost or
duplicated (CI checks: Lite + Dev + Office = full list, no overlap):
Lite has 63 packages (Xfce desktop in Spanish, Chase, WiFi,
firmware, Calamares, accessibility; no compilers or printer/scanner,
targeting an ISO under 1 GB, not yet measured in a real build), Dev
adds 7 build packages, and Office adds 11
printer/scanner packages.

They deliberately do not live in `config/package-lists/`, because
live-build includes every `*.list.chroot` list there in the ISO.
To build a profile, replace the full list with the Lite list (and
add Dev or Office as an extra list), after adjusting the build hook
(it tests `go`/`gcc`/`git` and enables `cups`), the `chaseos-listo`
marker (it reports the Go version) and the release assertions
(they require printing/scanning binaries). See README.md (Spanish)
for the full explanation.
