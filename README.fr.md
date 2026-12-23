<div align="center">

[Español](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md) · [हिन्दी](README.hi.md)

# 🐾 ChaseOS

### Mini système d'exploitation agent sur USB : démarrez le PC et Chase est déjà là

**Alpine Linux diskless en RAM + Chase dans la console + persistance dans `CHASEDATA`, sans rien installer sur le disque interne.**

[Vitrine](https://chase.lucasmateo.cloud) · [Chase, l'agent](https://github.com/iglm/chase)

[![Release de Chase](https://img.shields.io/badge/Chase-release%20m%C3%A1s%20reciente-2ea44f)](https://github.com/iglm/chase/releases/tag/v0.53)
[![Licence MIT](https://img.shields.io/badge/licencia-MIT-blue)](LICENSE)
[![Vitrine](https://img.shields.io/badge/vitrina-chase.lucasmateo.cloud-orange)](https://chase.lucasmateo.cloud)

![Architecture de démarrage : USB, Alpine Linux, Chase et persistance CHASEDATA](docs/assets/arquitectura-arranque.svg)

**Auteur : Lucas Mateo Tabares Franco · Licence MIT**

</div>

---

## Ce qu'est ChaseOS (et ce qu'il n'est pas)

**ChaseOS est le dépôt petit frère de [Chase](https://github.com/iglm/chase).** Chase reste l'agent : binaire Go unique, léger, cerveau Markdown à vous, outils locaux d'abord et modèle seulement quand il le faut. ChaseOS ne change pas ce schéma : c'est seulement la coquille minimale qui permet de démarrer un ordinateur x86_64 depuis une clé USB et de faire apparaître Chase directement dans la console, comme un mini système d'exploitation agent, sans rien installer sur le disque interne.

Les séparer est délibéré : l'agent évolue dans `iglm/chase` et la couche de démarrage, de persistance et de matériel évolue ici, sans mettre de logique de système d'exploitation dans l'agent ni de logique d'agent dans le démarrage.

> **La vérité qui ne se négocie pas : Chase utilise bien l'IA, de manière extrêmement efficace.** Le fréquent se résout avec des outils locaux exacts à 0 tokens ; le modèle n'entre que là où il apporte du langage ou du jugement. On ne dit jamais « il n'utilise pas d'IA ».

| Pièce | Dépôt | Responsabilité unique |
|---|---|---|
| **Chase** | [`iglm/chase`](https://github.com/iglm/chase) | L'agent : routeur, mémoire, outils, modèles, canaux, freins |
| **ChaseOS** | `iglm/chase-os` (ce dépôt) | Démarrage USB : Alpine diskless, console, réseau, persistance, mode |
| **Noyau Rust** | [`kernel-rust/`](kernel-rust/) | Voie native depuis zéro, étape 3 sans firmware : ExitBootServices, allocateur, GOP et PS/2 propres, vérifiée dans QEMU |
| **Vitrine** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) ([`site/`](site/)) | Installateurs, dépôts et présentation publique |

---

## Télécharger et installer

> **Honnêteté sur les releases :** ce dépôt (`iglm/chase-os`) **ne publie pas ses propres releases**. La couche `chaseusb.apkovl.tar.gz` voyage dans chaque release de Chase. Ne cherchez pas une release de ChaseOS : elle n'existe pas, et ce README n'en invente aucune.

| Ce que vous voulez | Où c'est | Comment |
|---|---|---|
| **Couche USB mini système d'exploitation** (`chaseusb.apkovl.tar.gz`) | [Dernière release de Chase](https://github.com/iglm/chase/releases/tag/v0.53) | Téléchargez-la depuis cette release, vérifiez son SHA-256 publié et suivez le [guide USB](docs/guia-usb.md) |
| **USB portable** (tourne dans un Windows/Linux/macOS déjà allumé) | Release de Chase + [guide USB portable](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) | Double-clic sur le lanceur ; config et cerveau restent sur la clé USB |
| **Préparer la clé USB démarrable pas à pas** | [docs/guia-usb.md](docs/guia-usb.md) | Alpine standard x86_64 + overlay à la racine + persistance `CHASEDATA` |
| **Essayer en live ou installer à côté de Windows** | [docs/live-e-instalador.md](docs/live-e-instalador.md) | `chase-install` détecte et montre le plan ; il ne rétrécit jamais Windows de lui-même |
| **Tous les installateurs et dépôts en un seul endroit** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) | Vitrine publique (source dans [`site/`](site/)) |
| **Construire la couche vous-même** | [`scripts/build-overlay.sh`](scripts/build-overlay.sh) | Voir « Construire la couche » ci-dessous |

### Démarrage en 6 étapes (résumé ; détail dans le [guide USB](docs/guia-usb.md))

1. Clé USB de 2 Go ou plus (8 Go si vous garderez des documents). **La préparer efface son contenu** : sauvegarde d'abord.
2. Téléchargez l'image **standard x86_64** d'Alpine Linux depuis son site officiel et vérifiez sa somme de contrôle.
3. Créez le média démarrable d'Alpine sur une partition FAT32 (`setup-bootable` est la voie officielle).
4. Copiez `chaseusb.apkovl.tar.gz` de la [release de Chase](https://github.com/iglm/chase/releases/tag/v0.53) à la racine de la partition de démarrage. Le nom compte : le hostname est `chaseusb`.
5. Créez la persistance : deuxième partition étiquetée exactement `CHASEDATA` (recommandé) ou dossier `ChaseUSB/` sur la partition de démarrage.
6. Démarrez depuis la clé USB (menu UEFI/BIOS). La première fois, Chase ouvre `setup` dans la console et garde la configuration sur la clé. Ne collez pas de clés dans des chats ni des dépôts.

## 📊 ChaseOS v0.53 et Chase v0.53 : versions, ISO et installateurs réels

Data verified against the real releases on 2026-12-23: [ChaseOS v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) (2026-12-22) is the bootable ISO with Chase v0.53 preloaded on Alpine Linux 3.25.1; [Chase v0.53](https://github.com/iglm/chase/releases/tag/v0.53) (2026-12-22) is the newest standalone agent. They are different versions and are not mixed.

### Current versions compared

| Piece | Version and date | What it is | Where |
|---|---|---|---|
| **ChaseOS** | v0.53 · 2026-12-23 | Bootable Alpine diskless operating system with Chase v0.53 preloaded | [release v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) |
| **Chase** | v0.53 · 2026-12-23 | The lightweight personal agent (single Go binary) for your everyday system | [release v0.53](https://github.com/iglm/chase/releases/tag/v0.53) |

### ChaseOS v0.53 ISOs (real sizes)

| Edition | Fichier (téléchargement direct) | Taille réelle |
|---|---|---|
| Lightweight desktop (recommended) | [chaseos-0.53-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-x86_64.iso) | 744 488 960 B |
| SHA-256 of the desktop ISO | [chaseos-0.53-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-x86_64.iso.sha256) | 90 B |
| Terminal only (old PCs or little RAM) | [chaseos-0.53-terminal-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-terminal-x86_64.iso) | 638 582 784 B |
| SHA-256 of the terminal ISO | [chaseos-0.53-terminal-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-terminal-x86_64.iso.sha256) | 99 B |
| Machine-readable release manifest | [latest.json](https://github.com/iglm/chase-os/releases/download/v0.53/latest.json) | 1 698 B |

#### ⬇️ Quel fichier télécharger ? VirtualBox uniquement avec Other Linux (64-bit)

**Recommended download (only this one if in doubt): the desktop ISO
[`chaseos-0.53-x86_64.iso`](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-x86_64.iso)
(744,488,960 B).** The `terminal` ISO (638,582,784 B) is secondary,
console-only, for very old PCs or very little RAM (from 1 GB, versus
2 GB minimum / 4 GB recommended for desktop). The `.sha256` files and
`latest.json` are verification/metadata only and boot nothing.
Visual guide: [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud/#descargar-chaseos).

**VirtualBox:** New → name `ChaseOS v0.53`, **Type: Linux**,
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

### Que voulez-vous ? Où est-ce ? Comment faire ?

| What you want | Where | How |
|---|---|---|
| ISO booteable ChaseOS v0.53 | [release v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) | USB → live · [docs/iso-booteable.md](docs/iso-booteable.md) |
| `chaseusb.apkovl.tar.gz` | [Chase v0.53](https://github.com/iglm/chase/releases/download/v0.53/chaseusb.apkovl.tar.gz) · 9 278 324 B | Alpine + overlay + `CHASEDATA` · [docs/guia-usb.md](docs/guia-usb.md) |
| USB portable Windows/Linux/macOS | [Chase v0.53](https://github.com/iglm/chase/releases/download/v0.53/chase-usb-portable.zip) · 44 970 590 B | [docs/usb-portable.md](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) |
| `chase-install` | [docs/live-e-instalador.md](docs/live-e-instalador.md) | live → junto a Windows / todo el disco; nunca encoge Windows |
| `chase-semaforo` 🟢🟡🔴 | [rootfs/usr/local/bin/chase-semaforo](rootfs/usr/local/bin/chase-semaforo) | 🟢 live · 🟡 junto a Windows · 🔴 todavía no |
| Vitrina / Showcase | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud/) | [site/](site/) |
| `scripts/build-overlay.sh` | [scripts/build-overlay.sh](scripts/build-overlay.sh) | binario Chase verificado → `chaseusb.apkovl.tar.gz` |

### ChaseOS boot flow

```mermaid
flowchart TD
    USB["USB · ISO ChaseOS v0.53 o Alpine + chaseusb.apkovl.tar.gz"] --> ALP["Alpine Linux 3.25.1 diskless en RAM"]
    ALP --> DATA{"¿CHASEDATA verificada?"}
    DATA -->|"sí / yes"| PERS["Persistencia CHASEDATA / ChaseUSB"]
    DATA -->|"no"| RAM["Sesión RAM declarada"]
    PERS --> CH["Chase v0.53 en consola / escritorio"]
    RAM --> CH
    CH --> SEM["chase-semaforo 🟢🟡🔴 solo lectura"]
    SEM --> INST["chase-install: live · junto a Windows · todo el disco"]
```

---

## Comment ça marche

| Couche | Ce qu'elle fait |
|---|---|
| **Alpine Linux diskless** | Système minimal qui tourne en RAM depuis la clé USB ; le disque interne n'est pas touché |
| **Overlay `chaseusb.apkovl.tar.gz`** | Met Chase dans `/usr/local/bin/chase` et l'ouvre sur tty1 ; tty2/tty3 restent en secours |
| **Réseau filaire DHCP (`eth0`)** | Connectivité au démarrage par la voie fiable |
| **Persistance `CHASEDATA` / `ChaseUSB/`** | Hors RAM : là vivent `config/chase.env`, `cerebro/` et le mode de démarrage |
| **Telegram sûr par défaut** | En mode `chat`, il reste en `standby` pour ne pas voler les messages d'une autre instance ; seul le mode `telegram` explicite est l'unique écouteur actif du bot |

---

## Modes de démarrage

![Modes de ChaseOS : chat, telegram, desktop, scheduler et shell](docs/assets/modos.svg)

Le fichier `chase-usb-mode.txt` dans la persistance décide du mode. S'il n'existe pas, il est créé avec `chat`. Pour le changer, éditez-le depuis un autre ordinateur ou depuis la console de secours et redémarrez.

| Mode | Résultat | Telegram |
|---|---|---|
| `chat` (défaut) | Console principale avec Chase sur tty1 | `standby` : ne vole pas les messages |
| `telegram` | Chase écoute le bot comme instance active unique | Actif : ne l'utilisez que si aucun serveur/PC n'écoute le même bot |
| `desktop` | Interface locale de `chase desktop` | Selon la configuration ; le chat est la voie fiable sans navigateur |
| `scheduler` | Seulement le planificateur sûr de tâches | Sans écoute de chat |
| `shell` | Console de secours pour la maintenance | Éteint |

Détail complet : [docs/arquitectura.md](docs/arquitectura.md).

---

## Alpine aujourd'hui vs Rust demain

![Écosystème Chase : ChaseOS, Chase, GemBridge optionnel et vitrine](docs/assets/ecosistema.svg)

| | **ChaseOS sur Alpine (aujourd'hui)** | **ChaseOS natif en Rust (demain)** |
|---|---|---|
| État honnête | Produit en vigueur : Alpine diskless sur USB + Chase en console/desktop | Étape 2 vérifiée dans QEMU/OVMF : système de simple terminal, invite `chase>` avec de vraies commandes, vraie carte mémoire |
| Base | Alpine Linux minimal en RAM + overlay apkovl | Noyau propre depuis zéro dans [`kernel-rust/`](kernel-rust/), zéro crates externes |
| Agent | Chase (Go) qui tourne vraiment | Ne fait pas encore tourner l'agent |
| Persistance | `CHASEDATA` / `ChaseUSB/` | Quand il existera un disque et un espace utilisateur vérifiés |
| Live et installateur | Live depuis USB + `chase-install` avec plans et freins | Même contrat d'expérience ; on ne promet pas avant de l'avoir testé |
| Pour qui | L'utiliser aujourd'hui sur des PC x86_64, ranimer de vieux équipements | Construire, étape par étape, la base propre sans système d'exploitation dessous |

La voie Alpine est le produit qui fonctionne aujourd'hui et reste intacte ; la voie Rust naît en parallèle sans la freiner. Détail : [docs/kernel-rust.md](docs/kernel-rust.md) et [docs/vision.md](docs/vision.md).

---

## Live et installateur guidé

Comme en installant Linux : essayer en live depuis la clé USB sans toucher au disque et, de là, installer **juste à côté de Windows** (double démarrage) ou **en prenant tout le disque**. `chase-install` détecte, montre le plan et **ne rétrécit jamais la partition Windows de lui-même** : à côté de Windows, il n'installe que dans l'espace libre non alloué (minimum 16 Go) et guide pour réduire le volume depuis Windows lui-même si nécessaire. Sauvegarde d'abord, toujours. Détail : [docs/live-e-instalador.md](docs/live-e-instalador.md).

---

## Construire la couche

Téléchargez le binaire Linux x86_64 d'une [release de Chase](https://github.com/iglm/chase/releases), vérifiez son SHA-256 publié et :

```sh
sh scripts/build-overlay.sh /ruta/a/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

Le test simule les modes, les rôles Telegram, la persistance et le contenu de l'apkovl sans matériel. Préparer la clé USB et démarrer : [docs/guia-usb.md](docs/guia-usb.md).

---

## Limites honnêtes

| Limite | Ce que cela signifie en pratique |
|---|---|
| Seulement x86_64 (Intel/AMD) aujourd'hui | ARM, Raspberry Pi et Apple Silicon sont hors périmètre pour l'instant |
| Le réseau filaire est la voie fiable | Le Wi-Fi dépend de la puce et n'est promis sur aucun portable en particulier |
| La clé USB garde les clés dans `config/chase.env` | Traitez-la comme une clé : sauvegarde chiffrée et rotation si elle se perd |
| Il manque le test sur matériel réel par équipement | Il faut démarrer une clé USB concrète et confirmer réseau, console et persistance après redémarrage ; la couche se teste sans matériel avec [`tests/test-usb-os.sh`](tests/test-usb-os.sh) |
| Pas de release propre dans ce dépôt | L'overlay se télécharge depuis les [releases de Chase](https://github.com/iglm/chase/releases/tag/v0.53) |
| Noyau Rust à l'étape 3 | Il est déjà sorti des boot services : allocateur, écran GOP et clavier PS/2 propres, vérifiée dans QEMU en tapant après la sortie ; il ne fait pas encore tourner l'agent et ne promet pas de dates |

---

## Carte de la documentation bilingue

Toute la documentation existe en espagnol et en anglais, miroir complet.

| Sujet | Español | English |
|---|---|---|
| Vision : deux chemins, deux éditions | [docs/vision.md](docs/vision.md) | [docs/vision.en.md](docs/vision.en.md) |
| Architecture et frontière entre petits frères | [docs/arquitectura.md](docs/arquitectura.md) | [docs/architecture.en.md](docs/architecture.en.md) |
| Guide USB pas à pas | [docs/guia-usb.md](docs/guia-usb.md) | [docs/usb-guide.en.md](docs/usb-guide.en.md) |
| Noyau Rust natif | [docs/kernel-rust.md](docs/kernel-rust.md) | [docs/kernel-rust.en.md](docs/kernel-rust.en.md) |
| Live et installateur guidé | [docs/live-e-instalador.md](docs/live-e-instalador.md) | [docs/live-and-installer.en.md](docs/live-and-installer.en.md) |
| Interconnexions de l'écosystème | [docs/interconexiones-ecosistema.md](docs/interconexiones-ecosistema.md) | [docs/ecosystem-interconnections.en.md](docs/ecosystem-interconnections.en.md) |
| Philosophie | [docs/filosofia.md](docs/filosofia.md) | [docs/filosofia.en.md](docs/filosofia.en.md) |
| Licences et monétisation | [docs/licencias-monetizacion.md](docs/licencias-monetizacion.md) | [docs/licensing-monetization.en.md](docs/licensing-monetization.en.md) |
| Six stratégies appliquées | [docs/seis-estrategias-aplicadas.md](docs/seis-estrategias-aplicadas.md) | [docs/six-strategies-applied.en.md](docs/six-strategies-applied.en.md) |
| Deuxième avis de Gemini appliqué | [docs/segunda-opinion-gemini-aplicada.md](docs/segunda-opinion-gemini-aplicada.md) | [docs/gemini-second-opinion-applied.en.md](docs/gemini-second-opinion-applied.en.md) |
| Chase comme fournisseur de modèles locaux | [docs/chase-proveedor-modelos-locales.md](docs/chase-proveedor-modelos-locales.md) | [docs/chase-local-model-provider.en.md](docs/chase-local-model-provider.en.md) |
| Changements | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.en.md](CHANGELOG.en.md) |
| Vitrine (source) | [site/README.md](site/README.md) | [site/README.en.md](site/README.en.md) |

| Communauté et projet | Lien |
|---|---|
| Comment contribuer | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Code de conduite | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| Sécurité | [SECURITY.md](SECURITY.md) |
| Support | [SUPPORT.md](SUPPORT.md) |
| Avis de tiers | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) |
| Licence | [LICENSE](LICENSE) |

---

## Dons

Si ChaseOS vous sert, vous pouvez soutenir le travail de Lucas Mateo Tabares Franco :

- Binance Pay UID : `73300140`
- USDT (BEP20) : `0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC : `16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX (Tron/TRC20, minimum >0,99 TRX) : `TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

---

<div align="center">

**ChaseOS** · Auteur : **Lucas Mateo Tabares Franco** · Licence [MIT](LICENSE)

[Vitrine](https://chase.lucasmateo.cloud) · [Chase](https://github.com/iglm/chase) · [Releases de Chase](https://github.com/iglm/chase/releases/tag/v0.53)

*Chase utilise bien l'IA, de manière extrêmement efficace : outils locaux d'abord, modèle seulement quand il le faut.*

</div>

---

<!-- m374-mapa-visual -->
## 🗺️ Carte visuelle du dépôt

[![Last commit](https://img.shields.io/github/last-commit/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/commits) [![Repo size](https://img.shields.io/github/repo-size/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![Top language](https://img.shields.io/github/languages/top/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE) [![CI](https://github.com/iglm/chase-os/actions/workflows/ci.yml/badge.svg)](https://github.com/iglm/chase-os/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/releases/latest)

Cette carte résume seulement ce que le dépôt contient vraiment aujourd'hui : 143 fichiers dans l'arbre, langage principal Shell et licence MIT. Les badges ci-dessus sont dynamiques (dernier commit, taille et langage), pas des chiffres écrits à la main ; si le dépôt change, le badge change tout seul.

### Architecture et flux, en un coup d'œil

```mermaid
flowchart LR
  U["Clé USB ou ISO gravée"]
  B["Démarrage Alpine diskless en RAM"]
  CO["Console ou bureau léger avec Chase"]
  P["Persistance sur CHASEDATA"]
  K["Noyau Rust expérimental (kernel-rust/)"]
  D["Documentation (docs/)"]
  U --> B
  B --> CO
  CO --> P
  P --> CO
  K --> B
  D --> U
```

| Ce que vous cherchez | Où c'est | Comment l'utiliser / y entrer |
|---|---|---|
| Documentation (docs/) | [`docs/`](docs/) | Ouvrez le dossier ou fichier lié et suivez son README ou guide. |
| Noyau Rust expérimental (kernel-rust/) | [`kernel-rust/`](kernel-rust/) | Ouvrez le dossier ou fichier lié et suivez son README ou guide. |
| Démarrage Alpine diskless en RAM | [`rootfs-desktop/`](rootfs-desktop/) | Ouvrez le dossier ou fichier lié et suivez son README ou guide. |
| Démarrage Alpine diskless en RAM | [`rootfs/`](rootfs/) | Ouvrez le dossier ou fichier lié et suivez son README ou guide. |
| Scripts maison (scripts/) | [`scripts/`](scripts/) | Ouvrez le dossier ou fichier lié et suivez son README ou guide. |
| Profil de l'auteur | [`site/`](site/) | Ouvrez le dossier ou fichier lié et suivez son README ou guide. |
| Vérification et preuves | [`tests/`](tests/) | Ouvrez le dossier ou fichier lié et suivez son README ou guide. |
| Modèles et outils | [`tools/`](tools/) | Ouvrez le dossier ou fichier lié et suivez son README ou guide. |

### Formes, plateformes et versions réelles

| Forme / plateforme | Où c'est | Note honnête |
|---|---|---|
| ISO escritorio liviano v0.53 | [Release v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) | Téléchargement et notes sur la page des releases liée. |
| ISO solo terminal v0.53 | [Release v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) | Téléchargement et notes sur la page des releases liée. |
| Capa USB (chaseusb.apkovl) | [rootfs/](rootfs/) | Détail pas à pas dans les sections ci-dessus de ce README. |
| Kernel Rust experimental | [kernel-rust/](kernel-rust/) | Détail pas à pas dans les sections ci-dessus de ce README. |
| v0.53 · v0.52 · v0.49 · v0.39 | [Releases](https://github.com/iglm/chase-os/releases) | Téléchargement et notes sur la page des releases liée. |

Auteur : **Lucas Mateo Tabares Franco** · Licence MIT · Dépôt : [`iglm/chase-os`](https://github.com/iglm/chase-os)
