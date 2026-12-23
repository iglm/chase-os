<div align="center">

[Español](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md) · [हिन्दी](README.hi.md)

# 🐾 ChaseOS

### USB पर मिनी एजेंट ऑपरेटिंग सिस्टम: PC चालू करें और Chase पहले से वहाँ है

**RAM में Alpine Linux diskless + कंसोल में Chase + `CHASEDATA` में स्थायित्व, आंतरिक डिस्क पर कुछ भी स्थापित किए बिना।**

[शोकेस](https://chase.lucasmateo.cloud) · [Chase, एजेंट](https://github.com/iglm/chase)

[![Chase रिलीज़](https://img.shields.io/badge/Chase-release%20m%C3%A1s%20reciente-2ea44f)](https://github.com/iglm/chase/releases/tag/v0.54)
[![MIT लाइसेंस](https://img.shields.io/badge/licencia-MIT-blue)](LICENSE)
[![शोकेस](https://img.shields.io/badge/vitrina-chase.lucasmateo.cloud-orange)](https://chase.lucasmateo.cloud)

![बूट वास्तुकला: USB, Alpine Linux, Chase और CHASEDATA स्थायित्व](docs/assets/arquitectura-arranque.svg)

**लेखक: Lucas Mateo Tabares Franco · MIT लाइसेंस**

</div>

---

## ChaseOS क्या है (और क्या नहीं है)

**ChaseOS [Chase](https://github.com/iglm/chase) का छोटा भाई रिपॉज़िटरी है।** Chase ही एजेंट रहता है: एकल हल्का Go बाइनरी, आपका Markdown मस्तिष्क, पहले स्थानीय उपकरण और मॉडल केवल जब ज़रूरत हो। ChaseOS इस योजना को नहीं बदलता: यह केवल न्यूनतम खोल है जो x86_64 कंप्यूटर को USB से बूट करने देता है और Chase सीधे कंसोल में दिखाई देता है, मिनी एजेंट ऑपरेटिंग सिस्टम की तरह, आंतरिक डिस्क पर कुछ भी स्थापित किए बिना।

उन्हें अलग करना जानबूझकर है: एजेंट `iglm/chase` में विकसित होता है और बूट, स्थायित्व और हार्डवेयर परत यहाँ विकसित होती है, ऑपरेटिंग सिस्टम का तर्क एजेंट में डाले बिना और एजेंट का तर्क बूट में डाले बिना।

> **अपरिहार्य सत्य: Chase सचमुच AI का उपयोग करता है, अत्यंत कुशलता से।** बार-बार का काम सटीक स्थानीय उपकरणों से 0 tokens में हल होता है; मॉडल केवल वहाँ आता है जहाँ भाषा या निर्णय देता है। कभी नहीं कहा जाता «AI का उपयोग नहीं करता»।

| हिस्सा | रिपॉज़िटरी | एकमात्र ज़िम्मेदारी |
|---|---|---|
| **Chase** | [`iglm/chase`](https://github.com/iglm/chase) | एजेंट: राउटर, स्मृति, उपकरण, मॉडल, चैनल, ब्रेक |
| **ChaseOS** | `iglm/chase-os` (यह रिपॉज़िटरी) | USB बूट: Alpine diskless, कंसोल, नेटवर्क, स्थायित्व, मोड |
| **Rust कर्नेल** | [`kernel-rust/`](kernel-rust/) | शून्य से मूल मार्ग, फ़र्मवेयर बिना चरण 3: अपने ExitBootServices, आवंटक, GOP और PS/2, QEMU में सत्यापित |
| **शोकेस** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) ([`site/`](site/)) | इंस्टॉलर, रिपॉज़िटरी और सार्वजनिक प्रस्तुति |

---

## डाउनलोड और स्थापना

> **रिलीज़ों के बारे में ईमानदारी:** यह रिपॉज़िटरी (`iglm/chase-os`) **अपनी रिलीज़ प्रकाशित नहीं करती**। `chaseusb.apkovl.tar.gz` परत Chase की हर रिलीज़ के अंदर यात्रा करती है। ChaseOS रिलीज़ न खोजें: वह मौजूद नहीं है, और यह README कोई नहीं गढ़ता।

| आप क्या चाहते हैं | वह कहाँ है | कैसे |
|---|---|---|
| **USB मिनी ऑपरेटिंग सिस्टम परत** (`chaseusb.apkovl.tar.gz`) | [Chase नवीनतम रिलीज़](https://github.com/iglm/chase/releases/tag/v0.54) | उसे उस रिलीज़ से डाउनलोड करें, प्रकाशित SHA-256 सत्यापित करें और [USB मार्गदर्शिका](docs/guia-usb.md) का पालन करें |
| **पोर्टेबल USB** (पहले से चालू Windows/Linux/macOS के अंदर चलता है) | Chase रिलीज़ + [पोर्टेबल USB मार्गदर्शिका](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) | लॉन्चर पर दोहरा क्लिक; कॉन्फ़िग और मस्तिष्क USB में रहते हैं |
| **बूटयोग्य USB चरण-दर-चरण तैयार करना** | [docs/guia-usb.md](docs/guia-usb.md) | Alpine standard x86_64 + रूट में overlay + `CHASEDATA` स्थायित्व |
| **लाइव आज़माना या Windows के साथ स्थापित करना** | [docs/live-e-instalador.md](docs/live-e-instalador.md) | `chase-install` पहचानता और योजना दिखाता है; Windows को स्वयं कभी नहीं सिकोड़ता |
| **सभी इंस्टॉलर और रिपॉज़िटरी एक जगह** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) | सार्वजनिक शोकेस (स्रोत [`site/`](site/) में) |
| **परत स्वयं बनाना** | [`scripts/build-overlay.sh`](scripts/build-overlay.sh) | नीचे «परत बनाना» देखें |

### 6 चरणों में बूट (सारांश; विवरण [USB मार्गदर्शिका](docs/guia-usb.md) में)

1. 2 GB या अधिक का USB (दस्तावेज़ रखेंगे तो 8 GB)। **उसे तैयार करना उसकी सामग्री मिटा देता है**: पहले बैकअप।
2. Alpine Linux की **standard x86_64** छवि उसकी आधिकारिक साइट से डाउनलोड करें और चेकसम सत्यापित करें।
3. FAT32 विभाजन पर Alpine बूट माध्यम बनाएँ (`setup-bootable` आधिकारिक मार्ग है)।
4. [Chase रिलीज़](https://github.com/iglm/chase/releases/tag/v0.54) से `chaseusb.apkovl.tar.gz` बूट विभाजन की रूट में कॉपी करें। नाम महत्वपूर्ण है: hostname `chaseusb` है।
5. स्थायित्व बनाएँ: ठीक `CHASEDATA` लेबल वाला दूसरा विभाजन (अनुशंसित) या बूट विभाजन में `ChaseUSB/` फ़ोल्डर।
6. USB से बूट करें (UEFI/BIOS मेनू)। पहली बार Chase कंसोल में `setup` खोलता है और कॉन्फ़िगरेशन USB में रखता है। कुंजियाँ चैट या रिपॉज़िटरी में न चिपकाएँ।

## 📊 ChaseOS v0.54 और Chase v0.54: वास्तविक संस्करण, ISO और इंस्टॉलर

Data verified against the real releases on 2026-12-23: [ChaseOS v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) (2026-12-22) is the bootable ISO with Chase v0.54 preloaded on Alpine Linux 3.25.1; [Chase v0.54](https://github.com/iglm/chase/releases/tag/v0.54) (2026-12-22) is the newest standalone agent. They are different versions and are not mixed.

### Current versions compared

| Piece | Version and date | What it is | Where |
|---|---|---|---|
| **ChaseOS** | v0.54 · 2026-12-23 | Bootable Alpine diskless operating system with Chase v0.54 preloaded | [release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) |
| **Chase** | v0.54 · 2026-12-23 | The lightweight personal agent (single Go binary) for your everyday system | [release v0.54](https://github.com/iglm/chase/releases/tag/v0.54) |

### ChaseOS v0.54 ISOs (real sizes)

| Edition | फ़ाइल (सीधा डाउनलोड) | वास्तविक आकार |
|---|---|---|
| Lightweight desktop (recommended) | [chaseos-0.54-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-x86_64.iso) | 744 488 960 B |
| SHA-256 of the desktop ISO | [chaseos-0.54-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-x86_64.iso.sha256) | 90 B |
| Terminal only (old PCs or little RAM) | [chaseos-0.54-terminal-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-terminal-x86_64.iso) | 638 582 784 B |
| SHA-256 of the terminal ISO | [chaseos-0.54-terminal-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-terminal-x86_64.iso.sha256) | 99 B |
| Machine-readable release manifest | [latest.json](https://github.com/iglm/chase-os/releases/download/v0.54/latest.json) | 1 698 B |

#### ⬇️ कौन-सी फ़ाइल डाउनलोड करें? VirtualBox केवल Other Linux (64-bit) के साथ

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

### आप क्या चाहते हैं? कहाँ है? कैसे उपयोग करें?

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

## यह कैसे काम करता है

| परत | क्या करती है |
|---|---|
| **Alpine Linux diskless** | USB से RAM में चलने वाला न्यूनतम सिस्टम; आंतरिक डिस्क छुई नहीं जाती |
| **Overlay `chaseusb.apkovl.tar.gz`** | Chase को `/usr/local/bin/chase` में रखती और tty1 पर खोलती है; tty2/tty3 बचाव के लिए रहते हैं |
| **वायर्ड नेटवर्क DHCP (`eth0`)** | विश्वसनीय मार्ग से बूट पर कनेक्टिविटी |
| **स्थायित्व `CHASEDATA` / `ChaseUSB/`** | RAM के बाहर: वहाँ `config/chase.env`, `cerebro/` और बूट मोड रहते हैं |
| **Telegram डिफ़ॉल्ट से सुरक्षित** | `chat` मोड में `standby` रहता है ताकि दूसरे उदाहरण के संदेश न चुराए; केवल स्पष्ट `telegram` मोड bot का एकमात्र सक्रिय श्रोता है |

---

## बूट मोड

![ChaseOS के मोड: chat, telegram, desktop, scheduler और shell](docs/assets/modos.svg)

स्थायित्व में `chase-usb-mode.txt` फ़ाइल मोड तय करती है। यदि मौजूद नहीं, तो `chat` से बनती है। बदलने के लिए दूसरे कंप्यूटर या बचाव कंसोल से संपादित करें और पुनरारंभ करें।

| मोड | परिणाम | Telegram |
|---|---|---|
| `chat` (डिफ़ॉल्ट) | tty1 पर Chase वाला मुख्य कंसोल | `standby`: संदेश नहीं चुराता |
| `telegram` | Chase एकमात्र सक्रिय उदाहरण के रूप में bot सुनता है | सक्रिय: केवल तब उपयोग करें जब कोई सर्वर/PC वही bot न सुनता हो |
| `desktop` | `chase desktop` का स्थानीय इंटरफ़ेस | कॉन्फ़िगरेशन अनुसार; ब्राउज़र बिना चैट विश्वसनीय मार्ग है |
| `scheduler` | केवल सुरक्षित कार्य अनुसूचक | चैट श्रवण बिना |
| `shell` | रखरखाव के लिए बचाव कंसोल | बंद |

पूर्ण विवरण: [docs/arquitectura.md](docs/arquitectura.md)।

---

## आज Alpine बनाम कल Rust

![Chase पारिस्थितिकी: ChaseOS, Chase, वैकल्पिक GemBridge और शोकेस](docs/assets/ecosistema.svg)

| | **Alpine पर ChaseOS (आज)** | **Rust मूल ChaseOS (कल)** |
|---|---|---|
| ईमानदार स्थिति | वर्तमान उत्पाद: USB पर Alpine diskless + कंसोल/desktop में Chase | QEMU/OVMF में सत्यापित चरण 2: केवल टर्मिनल सिस्टम, असली आदेशों वाला `chase>` प्रॉम्प्ट, असली स्मृति मानचित्र |
| आधार | RAM में न्यूनतम Alpine Linux + apkovl overlay | [`kernel-rust/`](kernel-rust/) में शून्य से अपना कर्नेल, शून्य बाहरी crates |
| एजेंट | Chase (Go) सचमुच चलता है | अभी एजेंट नहीं चलाता |
| स्थायित्व | `CHASEDATA` / `ChaseUSB/` | जब सत्यापित डिस्क और उपयोगकर्ता-स्थान मौजूद हों |
| Live और इंस्टॉलर | USB से Live + योजनाओं और ब्रेक वाला `chase-install` | वही अनुभव अनुबंध; परीक्षण से पहले वादा नहीं |
| किसके लिए | आज x86_64 PC पर उपयोग करना, पुराने उपकरण पुनर्जीवित करना | चरण-दर-चरण नीचे ऑपरेटिंग सिस्टम बिना अपना आधार बनाना |

Alpine मार्ग वह उत्पाद है जो आज काम करता है और अक्षत रहता है; Rust मार्ग उसे रोके बिना समानांतर जन्म लेता है। विवरण: [docs/kernel-rust.md](docs/kernel-rust.md) और [docs/vision.md](docs/vision.md)।

---

## Live और निर्देशित इंस्टॉलर

Linux स्थापित करने की तरह: डिस्क छुए बिना USB से लाइव आज़माना और वहाँ से **Windows के ठीक बगल में स्थापित करना** (दोहरा बूट) या **पूरी डिस्क लेना**। `chase-install` पहचानता, योजना दिखाता और **Windows विभाजन को स्वयं कभी नहीं सिकोड़ता**: Windows के बगल में केवल असाइन न की गई खाली जगह (न्यूनतम 16 GB) में स्थापित करता है और ज़रूरत हो तो Windows स्वयं से वॉल्यूम घटाने का मार्गदर्शन करता है। पहले बैकअप, हमेशा। विवरण: [docs/live-e-instalador.md](docs/live-e-instalador.md)।

---

## परत बनाना

[Chase रिलीज़](https://github.com/iglm/chase/releases) से Linux x86_64 बाइनरी डाउनलोड करें, प्रकाशित SHA-256 सत्यापित करें और:

```sh
sh scripts/build-overlay.sh /ruta/a/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

परीक्षण हार्डवेयर बिना मोड, Telegram भूमिकाएँ, स्थायित्व और apkovl सामग्री का अनुकरण करता है। USB तैयार करना और बूट: [docs/guia-usb.md](docs/guia-usb.md)।

---

## ईमानदार सीमाएँ

| सीमा | व्यवहार में क्या अर्थ है |
|---|---|
| आज केवल x86_64 (Intel/AMD) | ARM, Raspberry Pi और Apple Silicon अभी बाहर हैं |
| वायर्ड नेटवर्क विश्वसनीय मार्ग है | Wi-Fi चिप पर निर्भर है और किसी भी लैपटॉप पर वादा नहीं |
| USB कुंजियाँ `config/chase.env` में रखता है | उसे चाबी की तरह मानें: एन्क्रिप्टेड बैकअप और खो जाए तो रोटेशन |
| प्रति उपकरण असली हार्डवेयर परीक्षण की कमी | ठोस USB बूट करके पुनरारंभ बाद नेटवर्क, कंसोल और स्थायित्व पुष्ट करना होगा; परत [`tests/test-usb-os.sh`](tests/test-usb-os.sh) से हार्डवेयर बिना परखी जाती है |
| इस रिपॉज़िटरी में अपनी रिलीज़ नहीं | overlay [Chase रिलीज़ों](https://github.com/iglm/chase/releases/tag/v0.54) से डाउनलोड होता है |
| Rust कर्नेल चरण 3 में | boot services से पहले ही निकल चुका: अपने आवंटक, GOP स्क्रीन और PS/2 कीबोर्ड, निकलने बाद टाइप करके QEMU में सत्यापित; अभी एजेंट नहीं चलाता और तिथियों का वादा नहीं करता |

---

## द्विभाषी दस्तावेज़ मानचित्र

सारा दस्तावेज़ स्पेनिश और अंग्रेज़ी में मौजूद है, पूर्ण दर्पण।

| विषय | Español | English |
|---|---|---|
| दृष्टि: दो मार्ग, दो संस्करण | [docs/vision.md](docs/vision.md) | [docs/vision.en.md](docs/vision.en.md) |
| वास्तुकला और छोटे भाइयों के बीच सीमा | [docs/arquitectura.md](docs/arquitectura.md) | [docs/architecture.en.md](docs/architecture.en.md) |
| USB चरण-दर-चरण मार्गदर्शिका | [docs/guia-usb.md](docs/guia-usb.md) | [docs/usb-guide.en.md](docs/usb-guide.en.md) |
| मूल Rust कर्नेल | [docs/kernel-rust.md](docs/kernel-rust.md) | [docs/kernel-rust.en.md](docs/kernel-rust.en.md) |
| Live और निर्देशित इंस्टॉलर | [docs/live-e-instalador.md](docs/live-e-instalador.md) | [docs/live-and-installer.en.md](docs/live-and-installer.en.md) |
| पारिस्थितिकी अंतर्संबंध | [docs/interconexiones-ecosistema.md](docs/interconexiones-ecosistema.md) | [docs/ecosystem-interconnections.en.md](docs/ecosystem-interconnections.en.md) |
| दर्शन | [docs/filosofia.md](docs/filosofia.md) | [docs/filosofia.en.md](docs/filosofia.en.md) |
| लाइसेंस और मुद्रीकरण | [docs/licencias-monetizacion.md](docs/licencias-monetizacion.md) | [docs/licensing-monetization.en.md](docs/licensing-monetization.en.md) |
| लागू छह रणनीतियाँ | [docs/seis-estrategias-aplicadas.md](docs/seis-estrategias-aplicadas.md) | [docs/six-strategies-applied.en.md](docs/six-strategies-applied.en.md) |
| लागू Gemini दूसरी राय | [docs/segunda-opinion-gemini-aplicada.md](docs/segunda-opinion-gemini-aplicada.md) | [docs/gemini-second-opinion-applied.en.md](docs/gemini-second-opinion-applied.en.md) |
| स्थानीय मॉडल प्रदाता के रूप में Chase | [docs/chase-proveedor-modelos-locales.md](docs/chase-proveedor-modelos-locales.md) | [docs/chase-local-model-provider.en.md](docs/chase-local-model-provider.en.md) |
| परिवर्तन | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.en.md](CHANGELOG.en.md) |
| शोकेस (स्रोत) | [site/README.md](site/README.md) | [site/README.en.md](site/README.en.md) |

| समुदाय और परियोजना | लिंक |
|---|---|
| योगदान कैसे करें | [CONTRIBUTING.md](CONTRIBUTING.md) |
| आचार संहिता | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| सुरक्षा | [SECURITY.md](SECURITY.md) |
| समर्थन | [SUPPORT.md](SUPPORT.md) |
| तृतीय-पक्ष सूचनाएँ | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) |
| लाइसेंस | [LICENSE](LICENSE) |

---

## दान

यदि ChaseOS आपके काम आता है, तो Lucas Mateo Tabares Franco के काम का समर्थन कर सकते हैं:

- Binance Pay UID: `73300140`
- USDT (BEP20): `0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC: `16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX (Tron/TRC20, न्यूनतम >0,99 TRX): `TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

---

<div align="center">

**ChaseOS** · लेखक: **Lucas Mateo Tabares Franco** · लाइसेंस [MIT](LICENSE)

[शोकेस](https://chase.lucasmateo.cloud) · [Chase](https://github.com/iglm/chase) · [Chase रिलीज़](https://github.com/iglm/chase/releases/tag/v0.54)

*Chase सचमुच AI का उपयोग करता है, अत्यंत कुशलता से: पहले स्थानीय उपकरण, मॉडल केवल जब ज़रूरत हो।*

</div>

---

<!-- m374-mapa-visual -->
## 🗺️ रिपॉज़िटरी का दृश्य मानचित्र

[![Last commit](https://img.shields.io/github/last-commit/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/commits) [![Repo size](https://img.shields.io/github/repo-size/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![Top language](https://img.shields.io/github/languages/top/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE) [![CI](https://github.com/iglm/chase-os/actions/workflows/ci.yml/badge.svg)](https://github.com/iglm/chase-os/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/releases/latest)

यह मानचित्र केवल वही सारांशित करता है जो रिपॉज़िटरी में आज सचमुच है: ट्री में 143 फ़ाइलें, मुख्य भाषा Shell और लाइसेंस MIT। ऊपर के बैज GitHub के गतिशील बैज हैं (अंतिम कमिट, आकार और भाषा), हाथ से लिखे आंकड़े नहीं; रिपॉज़िटरी बदले तो बैज अपने आप बदलता है।

### एक नज़र में आर्किटेक्चर और प्रवाह

```mermaid
flowchart LR
  U["USB ड्राइव या ISO"]
  B["Alpine डिस्कलेस RAM बूट"]
  CO["Chase वाला कंसोल या हल्का डेस्कटॉप"]
  P["CHASEDATA में स्थायित्व"]
  K["प्रयोगात्मक Rust कर्नेल (kernel-rust/)"]
  D["दस्तावेज़ (docs/)"]
  U --> B
  B --> CO
  CO --> P
  P --> CO
  K --> B
  D --> U
```

| आप क्या चाहते हैं | कहाँ है | कैसे उपयोग करें / प्रवेश करें |
|---|---|---|
| दस्तावेज़ (docs/) | [`docs/`](docs/) | लिंक किया फ़ोल्डर या फ़ाइल खोलें और उसके README या गाइड का पालन करें। |
| प्रयोगात्मक Rust कर्नेल (kernel-rust/) | [`kernel-rust/`](kernel-rust/) | लिंक किया फ़ोल्डर या फ़ाइल खोलें और उसके README या गाइड का पालन करें। |
| Alpine डिस्कलेस RAM बूट | [`rootfs-desktop/`](rootfs-desktop/) | लिंक किया फ़ोल्डर या फ़ाइल खोलें और उसके README या गाइड का पालन करें। |
| Alpine डिस्कलेस RAM बूट | [`rootfs/`](rootfs/) | लिंक किया फ़ोल्डर या फ़ाइल खोलें और उसके README या गाइड का पालन करें। |
| घरेलू स्क्रिप्ट (scripts/) | [`scripts/`](scripts/) | लिंक किया फ़ोल्डर या फ़ाइल खोलें और उसके README या गाइड का पालन करें। |
| लेखक प्रोफ़ाइल | [`site/`](site/) | लिंक किया फ़ोल्डर या फ़ाइल खोलें और उसके README या गाइड का पालन करें। |
| सत्यापन और प्रमाण | [`tests/`](tests/) | लिंक किया फ़ोल्डर या फ़ाइल खोलें और उसके README या गाइड का पालन करें। |
| टेम्पलेट और उपकरण | [`tools/`](tools/) | लिंक किया फ़ोल्डर या फ़ाइल खोलें और उसके README या गाइड का पालन करें। |

### वास्तविक रूप, प्लेटफ़ॉर्म और संस्करण

| रूप / प्लेटफ़ॉर्म | कहाँ है | ईमानदार टिप्पणी |
|---|---|---|
| ISO escritorio liviano v0.54 | [Release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) | लिंक किए releases पृष्ठ पर डाउनलोड और नोट्स देखें। |
| ISO solo terminal v0.54 | [Release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) | लिंक किए releases पृष्ठ पर डाउनलोड और नोट्स देखें। |
| Capa USB (chaseusb.apkovl) | [rootfs/](rootfs/) | इस README के ऊपर के खंडों में चरण-दर-चरण विवरण है। |
| Kernel Rust experimental | [kernel-rust/](kernel-rust/) | इस README के ऊपर के खंडों में चरण-दर-चरण विवरण है। |
| v0.54 · v0.52 · v0.49 · v0.39 | [Releases](https://github.com/iglm/chase-os/releases) | लिंक किए releases पृष्ठ पर डाउनलोड और नोट्स देखें। |

लेखक: **Lucas Mateo Tabares Franco** · लाइसेंस MIT · रिपॉज़िटरी: [`iglm/chase-os`](https://github.com/iglm/chase-os)
