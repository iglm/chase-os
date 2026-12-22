# Testing ChaseOS on real hardware — today's guide

[Español](prueba-hardware-real.md) · [English](real-hardware-test.en.md)

Author: Lucas Mateo Tabares Franco · MIT License

This is the first test on a real machine. Until today the ISO
was only tested in a virtual machine (QEMU), so your test is
the gate: whatever happens here outranks any promise. The
test is **live from USB**: the system runs in RAM, the
internal disk is untouched, and after shutdown and removing
the USB the machine is exactly as before.

## 1. Download and verify

- **Lightweight desktop** (recommended): the `x86_64` ISO
  without "terminal" in its name, from the release handed
  to you today with its direct link and SHA-256. Note:
  `releases/latest` may still show the previous ISO without
  Wi-Fi until this one is published.
- **Terminal only**: for low-RAM machines.
- **Honest RAM**: the whole system lives in RAM. Desktop:
  4 GB recommended. Terminal: 2 GB minimum.
- Verify SHA-256 against the `.sha256` in the same release
  before writing. Windows:
  `Get-FileHash .\the-iso.iso -Algorithm SHA256`; Linux:
  `sha256sum -c the-iso.iso.sha256`.

## 2. Write to USB

- **Windows**: Rufus or balenaEtcher; pick the ISO and your
  USB. The USB is fully erased, back it up first.
- **Linux**: balenaEtcher, or
  `sudo dd if=the-iso.iso of=/dev/sdX bs=4M status=progress conv=fsync`
  with `sdX` replaced by your USB (check with `lsblk`:
  picking the wrong disk erases that disk).

## 3. Boot without installing

1. Shut the machine down fully (not suspend).
2. Power on and open the boot menu (usually F12, F8, Esc
   or F2) and choose the USB.
3. In the ChaseOS menu keep "lightweight desktop" or pick
   "terminal only". Install nothing today: installing
   beside Windows stays blocked until this test with a
   backup.
4. If the machine says "Secure Boot Violation", note it or
   photograph it: the normal ISO is unsigned because
   Alpine publishes no signed artifacts, and the signed
   variant is built separately. The exact message is the
   data we need.

## 4. What to test, in order

1. **Boot**: reaches desktop or console without hanging.
2. **Display, keyboard, mouse/touchpad** respond; Latin
   American layout by default.
3. **Welcome**: right-click desktop → "Que probar hoy",
   or `chase-bienvenida` in a terminal.
4. **Wired network**: plug the cable; it comes up alone.
5. **Wi-Fi**: menu → "Conectar wifi" or `chase-wifi`.
   The key stays only in RAM.
6. **Diagnostics**: `chaseos-diag` — traffic lights for
   machine, network, Wi-Fi, disk and Chase, with a next
   step when something is not green.
7. **Chase answers** in console or browser (Chase
   Desktop). Without a key it still solves local work at
   0 tokens; `chase-asistente` picks a model.
8. **New packages**: `nano`, `htop`, `tmux`, `rg`,
   `eza`, `fd`, `hx` (helix), `dust`, `sd`, `lspci`,
   `lsusb`, `smartctl`, and on the desktop files
   (pcmanfm), PDF (mupdf), images (feh) and a graphical
   editor (mousepad).
9. **Rustyard**: `rustyard search grep` finds Rust
   alternatives; installing happens only on your order
   with confirmation and checksum verification.
10. **TOON**: `chaseos-toon ejemplo` shows JSON vs TOON
    and estimated tokens for that example.
11. **Clean shutdown**: menu → "Apagar". Remove the USB
    and power on: your usual system, intact.

## 5. If something fails

Note which step you were on and send one of these:

- The `chaseos-diag` output (a readable photo works).
- The file from `chaseos-diag exportar`, saved on the USB.
- A photo of the screen with the exact message.

With the exact failure it gets fixed; without it, guessing.

## What this improvement added

- **Declared Alpine packages**: common Wi-Fi/network/
  graphics firmware and drivers, `wpa_supplicant` + `iw` +
  `dhcpcd` for real Wi-Fi, diagnostics and rescue tools,
  a decent editor and terminal, PDF and file viewers,
  fonts and Spanish, and Rust alternatives from the
  Rustyard catalog that fit with real utility.
- **Own tools in Go**: `chaseos-diag` (parallel
  diagnostics with goroutines, context and bounds) and
  `chaseos-toon` (TOON token saving for tables), static
  binaries with no dependencies.
- **Rustyard CLI** preloaded and SHA-256 verified:
  searching is free, installing only with your
  confirmation.

Honest limits: still untested on real hardware until your
test today; the browser stays lightweight (NetSurf), not a
full browser; Cypress (CYW) firmware was left out for size,
so a laptop with that chip may see no Wi-Fi and diagnostics
will say so; binaries Rustyard installs come from its
catalog and some may not run on this musl ISO, which is why
installing needs your confirmation; unencrypted USB
persistence is a key, treat it as one.
