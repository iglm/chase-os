<div align="center">

[Español](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md) · [हिन्दी](README.hi.md)

# 🐾 ChaseOS

### Mini-Agenten-Betriebssystem auf USB: PC starten und Chase ist schon da

**Alpine Linux diskless im RAM + Chase auf der Konsole + Persistenz in `CHASEDATA`, ohne etwas auf der internen Platte zu installieren.**

[Schaufenster](https://chase.lucasmateo.cloud) · [Chase, der Agent](https://github.com/iglm/chase)

[![Chase-Release](https://img.shields.io/badge/Chase-release%20m%C3%A1s%20reciente-2ea44f)](https://github.com/iglm/chase/releases/latest)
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
| **USB-Mini-Betriebssystem-Schicht** (`chaseusb.apkovl.tar.gz`) | [Neuestes Chase-Release](https://github.com/iglm/chase/releases/latest) | Lade sie aus diesem Release, verifiziere ihr veröffentlichtes SHA-256 und folge der [USB-Anleitung](docs/guia-usb.md) |
| **Portabler USB** (läuft in bereits eingeschaltetem Windows/Linux/macOS) | Chase-Release + [Anleitung portabler USB](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) | Doppelklick auf den Starter; Konfiguration und Gehirn bleiben auf dem USB |
| **Bootfähigen USB Schritt für Schritt vorbereiten** | [docs/guia-usb.md](docs/guia-usb.md) | Alpine standard x86_64 + Overlay im Wurzelverzeichnis + `CHASEDATA`-Persistenz |
| **Live testen oder neben Windows installieren** | [docs/live-e-instalador.md](docs/live-e-instalador.md) | `chase-install` erkennt und zeigt den Plan; es verkleinert Windows niemals von sich aus |
| **Alle Installer und Repos an einem Ort** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) | Öffentliches Schaufenster (Quelle in [`site/`](site/)) |
| **Die Schicht selbst bauen** | [`scripts/build-overlay.sh`](scripts/build-overlay.sh) | Siehe „Die Schicht bauen“ unten |

### Boot in 6 Schritten (Zusammenfassung; Detail in der [USB-Anleitung](docs/guia-usb.md))

1. USB mit 2 GB oder mehr (8 GB, wenn du Dokumente speichern wirst). **Ihn vorzubereiten löscht seinen Inhalt**: zuerst Backup.
2. Lade das **standard x86_64**-Image von Alpine Linux von seiner offiziellen Seite und verifiziere seine Prüfsumme.
3. Erstelle das bootfähige Alpine-Medium auf einer FAT32-Partition (`setup-bootable` ist der offizielle Weg).
4. Kopiere `chaseusb.apkovl.tar.gz` aus dem [Chase-Release](https://github.com/iglm/chase/releases/latest) ins Wurzelverzeichnis der Boot-Partition. Der Name zählt: der Hostname ist `chaseusb`.
5. Erstelle die Persistenz: zweite Partition, exakt `CHASEDATA` beschriftet (empfohlen), oder Ordner `ChaseUSB/` auf der Boot-Partition.
6. Starte vom USB (UEFI/BIOS-Menü). Beim ersten Mal öffnet Chase `setup` auf der Konsole und speichert die Konfiguration auf dem USB. Füge keine Schlüssel in Chats oder Repos ein.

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
| Kein eigenes Release in diesem Repo | Das Overlay wird aus den [Chase-Releases](https://github.com/iglm/chase/releases/latest) heruntergeladen |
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

[Schaufenster](https://chase.lucasmateo.cloud) · [Chase](https://github.com/iglm/chase) · [Chase-Releases](https://github.com/iglm/chase/releases/latest)

*Chase nutzt sehr wohl KI, extrem effizient: lokale Werkzeuge zuerst, Modell nur, wenn nötig.*

</div>
