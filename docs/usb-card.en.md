# ChaseOS — Boot card (print it and stick it on the USB stick)

[Español](tarjeta-usb.md) · [English](usb-card.en.md)

> Honest version as of 2026-12-18: the current published ISO is
> **ChaseOS v0.59-debian** with Chase v0.59 preloaded (single lightweight Debian ISO; standalone agent at Chase v0.59
> recommended, plus terminal-only, each with its `.sha256`, in the
> `iglm/chase-os` releases). The `-secureboot` variant is not a file in
> that release: it is built locally. Real-hardware testing per model is
> still pending; this card does not promise it.

## For whoever prepares the stick

1. **One recommended edition:** lightweight desktop
   (`chaseos-0.59-debian-x86_64.iso`). Do not make someone who does not know
   what Secure Boot is choose between several ISOs; terminal-only
   (`chaseos-0.59-debian-x86_64.iso`) is for very old or low-RAM PCs.
2. **Writing erases the stick, not the disk, if you pick right:**
   unplug other sticks, confirm size and name out loud, and verify the
   SHA-256 yourself before writing.
3. **Persistence is not built in under DD mode:** written with dd/Rufus
   DD mode the session lives in RAM and is lost at shutdown, unless you
   create the `CHASEDATA` partition in the free space and prove it by
   booting twice (the second boot must remember). Otherwise say it
   plainly: "one-day trial, it does not save".
4. **The stick stores keys in plain text by default:** treat it like
   your house key. ChaseOS declares this on the first screen. If it is
   lost, revoke the Telegram token and rotate API keys that same day.
   Optional LUKS: see the [USB guide](usb-guide.en.md).
5. **Secure Boot:** if the PC says "Secure Boot Violation", the regular
   ISO is unsigned. Do not disable anything blindly: the `-secureboot`
   variant is built locally per the [ISO guide](iso-booteable.en.md).
6. **Traffic light:** `chase-semaforo` is a read-only command that says
   whether trying is green and what blocks installing. Run it yourself
   on the first screen if the person may install one day; installing
   alongside Windows stays blocked until tested on real hardware with a
   backup.

## For whoever boots it

**Trying ChaseOS does not touch your computer's disk.** It runs in
memory from the stick: it installs nothing, deletes no Windows, changes
none of your files. If something goes wrong: power off, remove the
stick, power on normally. Your computer is exactly as it was.

## Booting from the stick

1. Power the computer off. Plug in the Chase stick.
2. Power on and press your brand's key repeatedly: **Dell** F12 ·
   **HP** Esc then F9 · **Lenovo** F12 · **Asus** F8 · **MSI** F11 ·
   **Acer** F12 · **Samsung** F10.
3. In the menu pick the stick — it usually shows its brand or
   "UEFI: USB". Never pick the internal disk: that is your Windows, it
   is not touched.
4. If you see the Chase desktop, you are in. If you see Windows,
   nothing bad happened: it just booted as always; power off and retry,
   pressing the key from power-on.

## Leaving without fear

Shut down from the menu when you can (so the stick finishes saving),
remove the stick, and power on normally. Nothing was installed.
