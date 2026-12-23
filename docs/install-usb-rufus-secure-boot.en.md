# Install ChaseOS on a USB with Rufus (and what to do about "Secure Boot Violation")

[Español](instalar-usb-rufus-secure-boot.md) · [English](install-usb-rufus-secure-boot.en.md)

Author: Lucas Mateo Tabares Franco · MIT License

Born from a real test on 23 December 2026: ChaseOS booted from USB on
an HP laptop, after Rufus and the PC's Secure Boot lock. Simple steps:

1. **Rufus:** pick your USB (it gets erased), SELECT
   `chaseos-0.54-x86_64.iso`, keep **MBR**, **BIOS or UEFI**, **FAT32**,
   no persistent partition, then START.
2. **Boot from USB:** restart, open the boot menu (HP: Esc then F9;
   Lenovo/Dell/Acer: F12; Asus: Esc/F8) and choose the USB drive.
3. **"Secure Boot Violation"** means the PC only boots Microsoft-signed
   systems and the normal ChaseOS ISO is not signed yet. On HP: Esc →
   **F10** (BIOS Setup) → **Boot Options** tab → **Secure Boot** →
   **Disabled** → F10 to save → Esc → **F9** → choose the USB. Other
   brands: find Secure Boot under Boot/Security, set Disabled, save.
   Re-enable it afterwards if you like; keep your BitLocker recovery
   key handy if you use BitLocker. Live USB mode does not touch your
   disk or Windows.
4. **Signed shim:** the `-secureboot` variant (Microsoft-signed shim →
   signed GRUB → signed kernel) builds locally and is QEMU/OVMF
   tested, but is not yet a release asset; publishing it needs CI
   builds, real-hardware tests with Secure Boot on, and license/source
   declarations. Full Spanish guide:
   [instalar-usb-rufus-secure-boot.md](instalar-usb-rufus-secure-boot.md).
