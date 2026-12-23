<div align="center">

[Español](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md) · [हिन्दी](README.hi.md)

# 🐾 ChaseOS

### Mini-Agenten-Betriebssystem auf USB: PC starten und Chase ist schon da

**Alpine Linux diskless im RAM + Chase auf der Konsole + Persistenz in `CHASEDATA`, ohne etwas auf der internen Platte zu installieren.**

[Schaufenster](https://chase.lucasmateo.cloud) · [Chase, der Agent](https://github.com/iglm/chase)

[![Chase-Release](https://img.shields.io/badge/Chase-release%20m%C3%A1s%20reciente-2ea44f)](https://github.com/iglm/chase/releases/tag/v0.54)
[![MIT-Lizenz](https://img.shields.io/badge/licencia-MIT-blue)](LICENSE)
[![Schaufenster](https://img.shields.io/badge/vitrina-chase.lucasmateo.cloud-orange)](https://chase.lucasmateo.cloud)

![Boot-Architektur: USB, Alpine Linux, Chase und CHASEDATA-Persistenz](docs/assets/arquitectura-arranque.svg)

**Autor: Lucas Mateo Tabares Franco · MIT-Lizenz**

</div>

---

## Was ChaseOS ist (und was nicht)

**ChaseOS ist das kleine Bruder-Repo von [Chase](https://github.com/iglm/chase).** Chase bleibt der Agent: ein einziges leichtes Go-Binary, dein eigenes Markdown-Gehirn, lokale Werkzeuge zuerst und Modell nur, wenn nötig. ChaseOS ändert dieses Schema nicht: es ist nur die minimale Schale, die es erlaubt, einen x86_64-Computer von einem USB-Stick zu starten und Chase direkt auf der Konsole erscheinen zu lassen, wie ein Mini-Agenten-Betriebssystem, ohne etwas auf der internen Platte zu installieren.

Sie zu trennen ist Absicht: der Agent entwickelt sich in `iglm/chase` und die Boot-, Persistenz- und Hardwareschicht entwickelt sich hier, ohne Betriebssystem-Logik in den Agenten oder Agenten-Logik in den Bootvorgang zu stecken.

> **Die nicht verhandelbare Wahrheit: Chase nutzt sehr wohl KI, extrem effizient.** Häufiges wird mit exakten lokalen Werkzeugen für 0 Tokens gelöst; das Modell kommt nur dort hinzu, wo es Sprache oder Urteil beiträgt. Niemals wird gesagt „nutzt keine KI“.

| Teil | Repo | Einzige Verantwortung |
|---|---|---|
| **Chase** | [`iglm/chase`](https://github.com/iglm/chase) | Der Agent: Router, Gedächtnis, Werkzeuge, Modelle, Kanäle, Bremsen |
| **ChaseOS** | `iglm/chase-os` (dieses Repo) | USB-Boot: Alpine diskless, Konsole, Netzwerk, Persistenz, Modus |
| **Rust-Kernel** | [`kernel-rust/`](kernel-rust/) | Nativer Weg von null, Stufe 3 ohne Firmware: eigene ExitBootServices, Allokator, GOP und PS/2, in QEMU verifiziert |
| **Schaufenster** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) ([`site/`](site/)) | Installer, Repos und öffentliche Präsentation |

---

## Herunterladen und installieren

> **Ehrlichkeit bei Releases:** dieses Repo (`iglm/chase-os`) **veröffentlicht keine eigenen Releases**. Die Schicht `chaseusb.apkovl.tar.gz` reist in jedem Chase-Release mit. Suche kein ChaseOS-Release: es existiert nicht, und dieses README erfindet keins.

| Was du willst | Wo es ist | Wie |
|---|---|---|
| **USB-Mini-Betriebssystem-Schicht** (`chaseusb.apkovl.tar.gz`) | [Neuestes Chase-Release](https://github.com/iglm/chase/releases/tag/v0.54) | Lade sie aus diesem Release, verifiziere ihr veröffentlichtes SHA-256 und folge der [USB-Anleitung](docs/guia-usb.md) |
| **Portabler USB** (läuft in bereits eingeschaltetem Windows/Linux/macOS) | Chase-Release + [Anleitung portabler USB](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) | Doppelklick auf den Starter; Konfiguration und Gehirn bleiben auf dem USB |
| **Bootfähigen USB Schritt für Schritt vorbereiten** | [docs/guia-usb.md](docs/guia-usb.md) | Alpine standard x86_64 + Overlay im Wurzelverzeichnis + `CHASEDATA`-Persistenz |
| **Live testen oder neben Windows installieren** | [docs/live-e-instalador.md](docs/live-e-instalador.md) | `chase-install` erkennt und zeigt den Plan; es verkleinert Windows niemals von sich aus |
| **Alle Installer und Repos an einem Ort** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) | Öffentliches Schaufenster (Quelle in [`site/`](site/)) |
| **Die Schicht selbst bauen** | [`scripts/build-overlay.sh`](scripts/build-overlay.sh) | Siehe „Die Schicht bauen“ unten |

### Boot in 6 Schritten (Zusammenfassung; Detail in der [USB-Anleitung](docs/guia-usb.md))

1. USB mit 2 GB oder mehr (8 GB, wenn du Dokumente speichern wirst). **Ihn vorzubereiten löscht seinen Inhalt**: zuerst Backup.
2. Lade das **standard x86_64**-Image von Alpine Linux von seiner offiziellen Seite und verifiziere seine Prüfsumme.
3. Erstelle das bootfähige Alpine-Medium auf einer FAT32-Partition (`setup-bootable` ist der offizielle Weg).
4. Kopiere `chaseusb.apkovl.tar.gz` aus dem [Chase-Release](https://github.com/iglm/chase/releases/tag/v0.54) ins Wurzelverzeichnis der Boot-Partition. Der Name zählt: der Hostname ist `chaseusb`.
5. Erstelle die Persistenz: zweite Partition, exakt `CHASEDATA` beschriftet (empfohlen), oder Ordner `ChaseUSB/` auf der Boot-Partition.
6. Starte vom USB (UEFI/BIOS-Menü). Beim ersten Mal öffnet Chase `setup` auf der Konsole und speichert die Konfiguration auf dem USB. Füge keine Schlüssel in Chats oder Repos ein.

## 📊 ChaseOS v0.54 und Chase v0.54: echte Versionen, ISOs und Installer

Data verified against the real releases on 2026-12-23: [ChaseOS v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) (2026-12-22) is the bootable ISO with Chase v0.54 preloaded on Alpine Linux 3.25.1; [Chase v0.54](https://github.com/iglm/chase/releases/tag/v0.54) (2026-12-22) is the newest standalone agent. They are different versions and are not mixed.

### Current versions compared

| Piece | Version and date | What it is | Where |
|---|---|---|---|
| **ChaseOS** | v0.54 · 2026-12-23 | Bootable Alpine diskless operating system with Chase v0.54 preloaded | [release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) |
| **Chase** | v0.54 · 2026-12-23 | The lightweight personal agent (single Go binary) for your everyday system | [release v0.54](https://github.com/iglm/chase/releases/tag/v0.54) |

### ChaseOS v0.54 ISOs (real sizes)

| Edition | Datei (Direktdownload) | Echte Größe |
|---|---|---|
| Lightweight desktop (recommended) | [chaseos-0.54-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-x86_64.iso) | 744 488 960 B |
| SHA-256 of the desktop ISO | [chaseos-0.54-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-x86_64.iso.sha256) | 90 B |
| Terminal only (old PCs or little RAM) | [chaseos-0.54-terminal-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-terminal-x86_64.iso) | 638 582 784 B |
| SHA-256 of the terminal ISO | [chaseos-0.54-terminal-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-terminal-x86_64.iso.sha256) | 99 B |
| Machine-readable release manifest | [latest.json](https://github.com/iglm/chase-os/releases/download/v0.54/latest.json) | 1 698 B |

#### ⬇️ Welche Datei herunterladen? VirtualBox nur mit Other Linux (64-bit)

**Recommended download (only this one if in doubt): the desktop ISO
[`chaseos-0.54-x86_64.iso`](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-x86_64.iso)
(744,488,960 B).** The `terminal` ISO (638,582,784 B) is secondary,
console-only, for very old PCs or very little RAM (from 1 GB, versus
2 GB minimum / 4 GB recommended for desktop). The `.sha256` files and
`latest.json` are verification/metadata only and boot nothing.
Visual guide: [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud/#descargar-chaseos).

**VirtualBox:** New → name `ChaseOS v0.54`, **Type: Linux**,
**Version: Other Linux (64-bit)** — **never 32-bit** (ChaseOS is
x86_64); RAM 4096 MB recommended (2048 MB desktop minimum, 1024 MB
terminal); dynamic VDI disk 16 GB (live mode installs nothing);
attach the desktop ISO in Settings → Storage; EFI optional (BIOS and
UEFI both boot; no Secure Boot); network NAT; Start. Full numbered
guide: [showcase](https://chase.lucasmateo.cloud/#virtualbox).

> **“kernel requires x86-64, only detected i686”** means the VM was
> created as 32-bit; the ISO is fine. Power off, set Settings →
> General → Basic to Linux / **Other Linux (64-bit)**, or create a
> new 64-bit VM and attach the same ISO. If no “(64-bit)” option
> appears, enable VT-x/AMD-V in BIOS/UEFI. Booting is tested in
> **QEMU** (UEFI/OVMF and BIOS); **VirtualBox and real hardware are
> still pending** until Lucas confirms boot on his machine.

**USB on a real PC?** Simple Rufus guide and what to do about "Secure Boot Violation" (HP: Esc, F10, disable Secure Boot, F9, pick the USB), tested on real hardware 2026-12-23: [docs/install-usb-rufus-secure-boot.en.md](docs/install-usb-rufus-secure-boot.en.md).

### Was willst du? Wo ist es? Wie geht es?

| What you want | Where | How |
|---|---|---|
| ISO booteable ChaseOS v0.54 | [release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) | USB → live · [docs/iso-booteable.md](docs/iso-booteable.md) |
| `chaseusb.apkovl.tar.gz` | [Chase v0.54](https://github.com/iglm/chase/releases/download/v0.54/chaseusb.apkovl.tar.gz) · 9 278 324 B | Alpine + overlay + `CHASEDATA` · [docs/guia-usb.md](docs/guia-usb.md) |
| USB portable Windows/Linux/macOS | [Chase v0.54](https://github.com/iglm/chase/releases/download/v0.54/chase-usb-portable.zip) · 44 970 590 B | [docs/usb-portable.md](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) |
| `chase-install` | [docs/live-e-instalador.md](docs/live-e-instalador.md) | live → junto a Windows / todo el disco; nunca encoge Windows |
| `chase-semaforo` 🟢🟡🔴 | [rootfs/usr/local/bin/chase-semaforo](rootfs/usr/local/bin/chase-semaforo) | 🟢 live · 🟡 junto a Windows · 🔴 todavía no |
| Vitrina / Showcase | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud/) | [site/](site/) |
| `scripts/build-overlay.sh` | [scripts/build-overlay.sh](scripts/build-overlay.sh) | binario Chase verificado → `chaseusb.apkovl.tar.gz` |

### ChaseOS boot flow

```mermaid
flowchart TD
    USB["USB · ISO ChaseOS v0.54 o Alpine + chaseusb.apkovl.tar.gz"] --> ALP["Alpine Linux 3.25.1 diskless en RAM"]
    ALP --> DATA{"¿CHASEDATA verificada?"}
    DATA -->|"sí / yes"| PERS["Persistencia CHASEDATA / ChaseUSB"]
    DATA -->|"no"| RAM["Sesión RAM declarada"]
    PERS --> CH["Chase v0.54 en consola / escritorio"]
    RAM --> CH
    CH --> SEM["chase-semaforo 🟢🟡🔴 solo lectura"]
    SEM --> INST["chase-install: live · junto a Windows · todo el disco"]
```

---

## Wie es funktioniert

| Schicht | Was sie tut |
|---|---|
| **Alpine Linux diskless** | Minimales System, das im RAM vom USB läuft; die interne Platte wird nicht berührt |
| **Overlay `chaseusb.apkovl.tar.gz`** | Legt Chase nach `/usr/local/bin/chase` und öffnet ihn auf tty1; tty2/tty3 bleiben zur Rettung |
| **Kabelnetz DHCP (`eth0`)** | Konnektivität beim Boot über den zuverlässigen Weg |
| **Persistenz `CHASEDATA` / `ChaseUSB/`** | Außerhalb des RAM: dort leben `config/chase.env`, `cerebro/` und der Boot-Modus |
| **Telegram standardmäßig sicher** | Im Modus `chat` bleibt es in `standby`, um keiner anderen Instanz Nachrichten zu stehlen; nur der explizite Modus `telegram` ist der einzige aktive Hörer des Bots |

---

## Boot-Modi

![Modi von ChaseOS: chat, telegram, desktop, scheduler und shell](docs/assets/modos.svg)

Die Datei `chase-usb-mode.txt` in der Persistenz entscheidet den Modus. Wenn sie nicht existiert, wird sie mit `chat` erstellt. Um ihn zu ändern, bearbeite sie von einem anderen Computer oder von der Rettungskonsole aus und starte neu.

| Modus | Ergebnis | Telegram |
|---|---|---|
| `chat` (Standard) | Hauptkonsole mit Chase auf tty1 | `standby`: stiehlt keine Nachrichten |
| `telegram` | Chase hört den Bot als einzige aktive Instanz | Aktiv: nutze ihn nur, wenn kein Server/PC denselben Bot hört |
| `desktop` | Lokale Oberfläche von `chase desktop` | Nach Konfiguration; der Chat ist der zuverlässige Weg ohne Browser |
| `scheduler` | Nur sicherer Aufgabenplaner | Ohne Chat-Hören |
| `shell` | Rettungskonsole für Wartung | Aus |

Volles Detail: [docs/arquitectura.md](docs/arquitectura.md).

---

## Alpine heute vs. Rust morgen

![Chase-Ökosystem: ChaseOS, Chase, optionales GemBridge und Schaufenster](docs/assets/ecosistema.svg)

| | **ChaseOS auf Alpine (heute)** | **Natives ChaseOS in Rust (morgen)** |
|---|---|---|
| Ehrlicher Stand | Geltendes Produkt: Alpine diskless auf USB + Chase auf Konsole/Desktop | Stufe 2 in QEMU/OVMF verifiziert: reines Terminalsystem, Prompt `chase>` mit echten Befehlen, echte Speicherkarte |
| Basis | Minimales Alpine Linux im RAM + apkovl-Overlay | Eigener Kernel von null in [`kernel-rust/`](kernel-rust/), null externe Crates |
| Agent | Chase (Go) läuft wirklich | Lässt den Agenten noch nicht laufen |
| Persistenz | `CHASEDATA` / `ChaseUSB/` | Wenn verifizierte Platte und Benutzerraum existieren |
| Live und Installer | Live vom USB + `chase-install` mit Plänen und Bremsen | Gleicher Erfahrungsvertrag; wird nicht versprochen, bevor es getestet ist |
| Für wen | Es heute auf x86_64-PCs nutzen, alte Geräte wiederbeleben | Stufe für Stufe die eigene Basis ohne Betriebssystem darunter bauen |

Der Alpine-Weg ist das Produkt, das heute funktioniert, und bleibt intakt; der Rust-Weg entsteht parallel, ohne ihn zu bremsen. Detail: [docs/kernel-rust.md](docs/kernel-rust.md) und [docs/vision.md](docs/vision.md).

---

## Live und geführter Installer

Wie beim Installieren von Linux: live vom USB testen, ohne die Platte zu berühren, und von dort **direkt neben Windows installieren** (Dual-Boot) oder **die ganze Platte übernehmen**. `chase-install` erkennt, zeigt den Plan und **verkleinert die Windows-Partition niemals von sich aus**: neben Windows installiert es nur in nicht zugewiesenem freiem Platz (mindestens 16 GB) und führt dazu, das Volume bei Bedarf aus Windows selbst zu verkleinern. Immer zuerst Backup. Detail: [docs/live-e-instalador.md](docs/live-e-instalador.md).

---

## Die Schicht bauen

Lade das Linux-x86_64-Binary aus einem [Chase-Release](https://github.com/iglm/chase/releases), verifiziere sein veröffentlichtes SHA-256 und:

```sh
sh scripts/build-overlay.sh /ruta/a/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

Der Test simuliert Modi, Telegram-Rollen, Persistenz und apkovl-Inhalt ohne Hardware. USB vorbereiten und starten: [docs/guia-usb.md](docs/guia-usb.md).

---

## Ehrliche Grenzen

| Grenze | Was es in der Praxis bedeutet |
|---|---|
| Heute nur x86_64 (Intel/AMD) | ARM, Raspberry Pi und Apple Silicon sind vorerst draußen |
| Kabelnetz ist der zuverlässige Weg | Wi-Fi hängt vom Chip ab und wird auf keinem beliebigen Laptop versprochen |
| Der USB speichert Schlüssel in `config/chase.env` | Behandle ihn wie einen Schlüssel: verschlüsseltes Backup und Rotation, wenn er verloren geht |
| Es fehlt der Test auf echter Hardware pro Gerät | Man muss einen konkreten USB starten und nach Neustart Netzwerk, Konsole und Persistenz bestätigen; die Schicht wird ohne Hardware mit [`tests/test-usb-os.sh`](tests/test-usb-os.sh) getestet |
| Kein eigenes Release in diesem Repo | Das Overlay wird aus den [Chase-Releases](https://github.com/iglm/chase/releases/tag/v0.54) heruntergeladen |
| Rust-Kernel in Stufe 3 | Er ist schon aus den Boot Services heraus: eigener Allokator, GOP-Bildschirm und PS/2-Tastatur, in QEMU durch Tippen nach dem Austritt verifiziert; er lässt den Agenten noch nicht laufen und verspricht keine Termine |

---

## Karte der zweisprachigen Dokumentation

Die ganze Dokumentation existiert auf Spanisch und Englisch, vollständiger Spiegel.

| Thema | Español | English |
|---|---|---|
| Vision: zwei Wege, zwei Ausgaben | [docs/vision.md](docs/vision.md) | [docs/vision.en.md](docs/vision.en.md) |
| Architektur und Grenze zwischen kleinen Brüdern | [docs/arquitectura.md](docs/arquitectura.md) | [docs/architecture.en.md](docs/architecture.en.md) |
| USB-Anleitung Schritt für Schritt | [docs/guia-usb.md](docs/guia-usb.md) | [docs/usb-guide.en.md](docs/usb-guide.en.md) |
| Nativer Rust-Kernel | [docs/kernel-rust.md](docs/kernel-rust.md) | [docs/kernel-rust.en.md](docs/kernel-rust.en.md) |
| Live und geführter Installer | [docs/live-e-instalador.md](docs/live-e-instalador.md) | [docs/live-and-installer.en.md](docs/live-and-installer.en.md) |
| Vernetzungen des Ökosystems | [docs/interconexiones-ecosistema.md](docs/interconexiones-ecosistema.md) | [docs/ecosystem-interconnections.en.md](docs/ecosystem-interconnections.en.md) |
| Philosophie | [docs/filosofia.md](docs/filosofia.md) | [docs/filosofia.en.md](docs/filosofia.en.md) |
| Lizenzen und Monetarisierung | [docs/licencias-monetizacion.md](docs/licencias-monetizacion.md) | [docs/licensing-monetization.en.md](docs/licensing-monetization.en.md) |
| Sechs angewandte Strategien | [docs/seis-estrategias-aplicadas.md](docs/seis-estrategias-aplicadas.md) | [docs/six-strategies-applied.en.md](docs/six-strategies-applied.en.md) |
| Angewandte zweite Meinung von Gemini | [docs/segunda-opinion-gemini-aplicada.md](docs/segunda-opinion-gemini-aplicada.md) | [docs/gemini-second-opinion-applied.en.md](docs/gemini-second-opinion-applied.en.md) |
| Chase als Anbieter lokaler Modelle | [docs/chase-proveedor-modelos-locales.md](docs/chase-proveedor-modelos-locales.md) | [docs/chase-local-model-provider.en.md](docs/chase-local-model-provider.en.md) |
| Änderungen | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.en.md](CHANGELOG.en.md) |
| Schaufenster (Quelle) | [site/README.md](site/README.md) | [site/README.en.md](site/README.en.md) |

| Gemeinschaft und Projekt | Link |
|---|---|
| Wie man beiträgt | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Verhaltenskodex | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| Sicherheit | [SECURITY.md](SECURITY.md) |
| Support | [SUPPORT.md](SUPPORT.md) |
| Hinweise Dritter | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) |
| Lizenz | [LICENSE](LICENSE) |

---

## Spenden

Wenn ChaseOS dir nützt, kannst du die Arbeit von Lucas Mateo Tabares Franco unterstützen:

- Binance Pay UID: `73300140`
- USDT (BEP20): `0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC: `16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX (Tron/TRC20, Minimum >0,99 TRX): `TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

---

<div align="center">

**ChaseOS** · Autor: **Lucas Mateo Tabares Franco** · Lizenz [MIT](LICENSE)

[Schaufenster](https://chase.lucasmateo.cloud) · [Chase](https://github.com/iglm/chase) · [Chase-Releases](https://github.com/iglm/chase/releases/tag/v0.54)

*Chase nutzt sehr wohl KI, extrem effizient: lokale Werkzeuge zuerst, Modell nur, wenn nötig.*

</div>

---

<!-- m374-mapa-visual -->
## 🗺️ Visuelle Karte des Repositorys

[![Last commit](https://img.shields.io/github/last-commit/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/commits) [![Repo size](https://img.shields.io/github/repo-size/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![Top language](https://img.shields.io/github/languages/top/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE) [![CI](https://github.com/iglm/chase-os/actions/workflows/ci.yml/badge.svg)](https://github.com/iglm/chase-os/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/releases/latest)

Diese Karte fasst nur zusammen, was das Repository heute wirklich enthält: 143 Dateien im Baum, Hauptsprache Shell und Lizenz MIT. Die Badges oben sind dynamische GitHub-Badges (letzter Commit, Größe und Sprache), keine handgeschriebenen Zahlen; ändert sich das Repo, ändert sich das Badge von selbst.

### Architektur und Ablauf auf einen Blick

```mermaid
flowchart LR
  U["USB-Stick oder gebrannte ISO"]
  B["Alpine-Diskless-Start im RAM"]
  CO["Konsole oder leichter Desktop mit Chase"]
  P["Persistenz auf CHASEDATA"]
  K["Experimenteller Rust-Kernel (kernel-rust/)"]
  D["Dokumentation (docs/)"]
  U --> B
  B --> CO
  CO --> P
  P --> CO
  K --> B
  D --> U
```

| Was du suchst | Wo es ist | Wie man es nutzt / hineinkommt |
|---|---|---|
| Dokumentation (docs/) | [`docs/`](docs/) | Öffne den verlinkten Ordner oder die Datei und folge der eigenen README oder Anleitung. |
| Experimenteller Rust-Kernel (kernel-rust/) | [`kernel-rust/`](kernel-rust/) | Öffne den verlinkten Ordner oder die Datei und folge der eigenen README oder Anleitung. |
| Alpine-Diskless-Start im RAM | [`rootfs-desktop/`](rootfs-desktop/) | Öffne den verlinkten Ordner oder die Datei und folge der eigenen README oder Anleitung. |
| Alpine-Diskless-Start im RAM | [`rootfs/`](rootfs/) | Öffne den verlinkten Ordner oder die Datei und folge der eigenen README oder Anleitung. |
| Hausskripte (scripts/) | [`scripts/`](scripts/) | Öffne den verlinkten Ordner oder die Datei und folge der eigenen README oder Anleitung. |
| Autorenprofil | [`site/`](site/) | Öffne den verlinkten Ordner oder die Datei und folge der eigenen README oder Anleitung. |
| Prüfung und Belege | [`tests/`](tests/) | Öffne den verlinkten Ordner oder die Datei und folge der eigenen README oder Anleitung. |
| Vorlagen und Werkzeuge | [`tools/`](tools/) | Öffne den verlinkten Ordner oder die Datei und folge der eigenen README oder Anleitung. |

### Echte Formen, Plattformen und Versionen

| Form / Plattform | Wo es ist | Ehrliche Notiz |
|---|---|---|
| ISO escritorio liviano v0.54 | [Release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) | Download und Hinweise auf der verlinkten Releases-Seite. |
| ISO solo terminal v0.54 | [Release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) | Download und Hinweise auf der verlinkten Releases-Seite. |
| Capa USB (chaseusb.apkovl) | [rootfs/](rootfs/) | Schritt-für-Schritt-Details in den Abschnitten oben in dieser README. |
| Kernel Rust experimental | [kernel-rust/](kernel-rust/) | Schritt-für-Schritt-Details in den Abschnitten oben in dieser README. |
| v0.54 · v0.52 · v0.49 · v0.39 | [Releases](https://github.com/iglm/chase-os/releases) | Download und Hinweise auf der verlinkten Releases-Seite. |

Autor: **Lucas Mateo Tabares Franco** · Lizenz MIT · Repository: [`iglm/chase-os`](https://github.com/iglm/chase-os)
