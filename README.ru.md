<div align="center">

[Español](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md) · [हिन्दी](README.hi.md)

# 🐾 ChaseOS

### Мини-операционная система агента на USB: включите ПК — и Chase уже там

**Alpine Linux diskless в RAM + Chase в консоли + постоянство в `CHASEDATA`, без установки чего-либо на внутренний диск.**

[Витрина](https://chase.lucasmateo.cloud) · [Chase, агент](https://github.com/iglm/chase)

[![Релиз Chase](https://img.shields.io/badge/Chase-release%20m%C3%A1s%20reciente-2ea44f)](https://github.com/iglm/chase/releases/tag/v0.54)
[![Лицензия MIT](https://img.shields.io/badge/licencia-MIT-blue)](LICENSE)
[![Витрина](https://img.shields.io/badge/vitrina-chase.lucasmateo.cloud-orange)](https://chase.lucasmateo.cloud)

![Архитектура загрузки: USB, Alpine Linux, Chase и постоянство CHASEDATA](docs/assets/arquitectura-arranque.svg)

**Автор: Lucas Mateo Tabares Franco · Лицензия MIT**

</div>

---

## Что такое ChaseOS (и чем не является)

**ChaseOS — младший брат-репозиторий [Chase](https://github.com/iglm/chase).** Chase остаётся агентом: единственный лёгкий бинарник на Go, ваш Markdown-мозг, локальные инструменты сначала и модель только когда нужно. ChaseOS не меняет эту схему: это лишь минимальная оболочка, позволяющая загрузить компьютер x86_64 с USB и чтобы Chase появился прямо в консоли, как мини-операционная система агента, без установки чего-либо на внутренний диск.

Разделять их — намеренно: агент развивается в `iglm/chase`, а слой загрузки, постоянства и оборудования развивается здесь, без внесения логики операционной системы в агента и логики агента в загрузку.

> **Не подлежащая переговорам правда: Chase действительно использует ИИ, чрезвычайно эффективно.** Частое решается точными локальными инструментами за 0 tokens; модель входит только там, где даёт язык или суждение. Никогда не говорится «не использует ИИ».

| Часть | Репозиторий | Единственная ответственность |
|---|---|---|
| **Chase** | [`iglm/chase`](https://github.com/iglm/chase) | Агент: маршрутизатор, память, инструменты, модели, каналы, тормоза |
| **ChaseOS** | `iglm/chase-os` (этот репозиторий) | Загрузка с USB: Alpine diskless, консоль, сеть, постоянство, режим |
| **Ядро Rust** | [`kernel-rust/`](kernel-rust/) | Нативный путь с нуля, этап 3 без прошивки: собственные ExitBootServices, аллокатор, GOP и PS/2, проверено в QEMU |
| **Витрина** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) ([`site/`](site/)) | Установщики, репозитории и публичное представление |

---

## Скачать и установить

> **Честность о релизах:** этот репозиторий (`iglm/chase-os`) **не публикует собственных релизов**. Слой `chaseusb.apkovl.tar.gz` путешествует внутри каждого релиза Chase. Не ищите релиз ChaseOS: его не существует, и этот README никакой не выдумывает.

| Что вы хотите | Где это | Как |
|---|---|---|
| **Слой USB мини-операционной системы** (`chaseusb.apkovl.tar.gz`) | [Последний релиз Chase](https://github.com/iglm/chase/releases/tag/v0.54) | Скачайте его из этого релиза, проверьте опубликованный SHA-256 и следуйте [руководству USB](docs/guia-usb.md) |
| **Портативный USB** (работает внутри уже включённого Windows/Linux/macOS) | Релиз Chase + [руководство портативного USB](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) | Двойной щелчок по запускателю; конфигурация и мозг остаются на USB |
| **Подготовить загрузочный USB пошагово** | [docs/guia-usb.md](docs/guia-usb.md) | Alpine standard x86_64 + overlay в корне + постоянство `CHASEDATA` |
| **Попробовать вживую или установить рядом с Windows** | [docs/live-e-instalador.md](docs/live-e-instalador.md) | `chase-install` обнаруживает и показывает план; никогда не сжимает Windows сам |
| **Все установщики и репозитории в одном месте** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) | Публичная витрина (исходник в [`site/`](site/)) |
| **Собрать слой самому** | [`scripts/build-overlay.sh`](scripts/build-overlay.sh) | См. «Собрать слой» ниже |

### Загрузка в 6 шагов (кратко; детали в [руководстве USB](docs/guia-usb.md))

1. USB на 2 ГБ или больше (8 ГБ, если будете хранить документы). **Его подготовка стирает содержимое**: сначала резервная копия.
2. Скачайте образ **standard x86_64** Alpine Linux с его официального сайта и проверьте контрольную сумму.
3. Создайте загрузочный носитель Alpine на разделе FAT32 (`setup-bootable` — официальный путь).
4. Скопируйте `chaseusb.apkovl.tar.gz` из [релиза Chase](https://github.com/iglm/chase/releases/tag/v0.54) в корень загрузочного раздела. Имя важно: hostname — `chaseusb`.
5. Создайте постоянство: второй раздел с меткой ровно `CHASEDATA` (рекомендуется) или папку `ChaseUSB/` на загрузочном разделе.
6. Загрузитесь с USB (меню UEFI/BIOS). В первый раз Chase открывает `setup` в консоли и сохраняет конфигурацию на USB. Не вставляйте ключи в чаты или репозитории.

## 📊 ChaseOS v0.54 и Chase v0.54: реальные версии, ISO и установщики

Data verified against the real releases on 2026-12-23: [ChaseOS v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) (2026-12-22) is the bootable ISO with Chase v0.54 preloaded on Alpine Linux 3.25.1; [Chase v0.54](https://github.com/iglm/chase/releases/tag/v0.54) (2026-12-22) is the newest standalone agent. They are different versions and are not mixed.

### Current versions compared

| Piece | Version and date | What it is | Where |
|---|---|---|---|
| **ChaseOS** | v0.54 · 2026-12-23 | Bootable Alpine diskless operating system with Chase v0.54 preloaded | [release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) |
| **Chase** | v0.54 · 2026-12-23 | The lightweight personal agent (single Go binary) for your everyday system | [release v0.54](https://github.com/iglm/chase/releases/tag/v0.54) |

### ChaseOS v0.54 ISOs (real sizes)

| Edition | Файл (прямая загрузка) | Реальный размер |
|---|---|---|
| Lightweight desktop (recommended) | [chaseos-0.54-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-x86_64.iso) | 744 488 960 B |
| SHA-256 of the desktop ISO | [chaseos-0.54-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-x86_64.iso.sha256) | 90 B |
| Terminal only (old PCs or little RAM) | [chaseos-0.54-terminal-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-terminal-x86_64.iso) | 638 582 784 B |
| SHA-256 of the terminal ISO | [chaseos-0.54-terminal-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-terminal-x86_64.iso.sha256) | 99 B |
| Machine-readable release manifest | [latest.json](https://github.com/iglm/chase-os/releases/download/v0.54/latest.json) | 1 698 B |

#### ⬇️ Какой файл скачать? VirtualBox только с Other Linux (64-bit)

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

### Что вы хотите? Где это? Как пользоваться?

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

## Как это работает

| Слой | Что делает |
|---|---|
| **Alpine Linux diskless** | Минимальная система, работающая в RAM с USB; внутренний диск не трогается |
| **Overlay `chaseusb.apkovl.tar.gz`** | Кладёт Chase в `/usr/local/bin/chase` и открывает его на tty1; tty2/tty3 остаются для спасения |
| **Проводная сеть DHCP (`eth0`)** | Связность при загрузке по надёжному пути |
| **Постоянство `CHASEDATA` / `ChaseUSB/`** | Вне RAM: там живут `config/chase.env`, `cerebro/` и режим загрузки |
| **Telegram безопасен по умолчанию** | В режиме `chat` остаётся в `standby`, чтобы не красть сообщения у другого экземпляра; только явный режим `telegram` — единственный активный слушатель бота |

---

## Режимы загрузки

![Режимы ChaseOS: chat, telegram, desktop, scheduler и shell](docs/assets/modos.svg)

Файл `chase-usb-mode.txt` в постоянстве решает режим. Если его нет, он создаётся с `chat`. Чтобы изменить его, отредактируйте его с другого компьютера или из спасательной консоли и перезагрузитесь.

| Режим | Результат | Telegram |
|---|---|---|
| `chat` (по умолчанию) | Главная консоль с Chase на tty1 | `standby`: не крадёт сообщения |
| `telegram` | Chase слушает бота как единственный активный экземпляр | Активен: используйте только если никакой сервер/ПК не слушает того же бота |
| `desktop` | Локальный интерфейс `chase desktop` | По конфигурации; чат — надёжный путь без браузера |
| `scheduler` | Только безопасный планировщик задач | Без слушания чата |
| `shell` | Спасательная консоль для обслуживания | Выключен |

Полные детали: [docs/arquitectura.md](docs/arquitectura.md).

---

## Alpine сегодня против Rust завтра

![Экосистема Chase: ChaseOS, Chase, необязательный GemBridge и витрина](docs/assets/ecosistema.svg)

| | **ChaseOS на Alpine (сегодня)** | **Нативный ChaseOS на Rust (завтра)** |
|---|---|---|
| Честное состояние | Действующий продукт: Alpine diskless на USB + Chase в консоли/desktop | Этап 2 проверен в QEMU/OVMF: система простого терминала, приглашение `chase>` с настоящими командами, настоящая карта памяти |
| Основа | Минимальный Alpine Linux в RAM + overlay apkovl | Собственное ядро с нуля в [`kernel-rust/`](kernel-rust/), ноль внешних crates |
| Агент | Chase (Go) действительно работает | Пока не запускает агента |
| Постоянство | `CHASEDATA` / `ChaseUSB/` | Когда будут проверенные диск и пользовательское пространство |
| Live и установщик | Live с USB + `chase-install` с планами и тормозами | Тот же контракт опыта; не обещается до проверки |
| Для кого | Использовать сегодня на ПК x86_64, оживлять старое оборудование | Строить, этап за этапом, собственную основу без операционной системы под ней |

Путь Alpine — продукт, который работает сегодня, и остаётся нетронутым; путь Rust рождается параллельно, не тормозя его. Детали: [docs/kernel-rust.md](docs/kernel-rust.md) и [docs/vision.md](docs/vision.md).

---

## Live и ведомый установщик

Как при установке Linux: попробовать вживую с USB, не трогая диск, и оттуда установить **прямо рядом с Windows** (двойная загрузка) или **заняв весь диск**. `chase-install` обнаруживает, показывает план и **никогда не сжимает раздел Windows сам**: рядом с Windows устанавливает только в нераспределённое свободное место (минимум 16 ГБ) и ведёт к уменьшению тома из самого Windows, если нужно. Сначала резервная копия, всегда. Детали: [docs/live-e-instalador.md](docs/live-e-instalador.md).

---

## Собрать слой

Скачайте бинарник Linux x86_64 из [релиза Chase](https://github.com/iglm/chase/releases), проверьте опубликованный SHA-256 и:

```sh
sh scripts/build-overlay.sh /ruta/a/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

Тест симулирует режимы, роли Telegram, постоянство и содержимое apkovl без оборудования. Подготовить USB и загрузиться: [docs/guia-usb.md](docs/guia-usb.md).

---

## Честные ограничения

| Ограничение | Что это значит на практике |
|---|---|
| Сегодня только x86_64 (Intel/AMD) | ARM, Raspberry Pi и Apple Silicon пока вне |
| Проводная сеть — надёжный путь | Wi-Fi зависит от чипа и не обещается на любом ноутбуке |
| USB хранит ключи в `config/chase.env` | Обращайтесь с ним как с ключом: зашифрованная резервная копия и ротация при потере |
| Не хватает теста на настоящем оборудовании по устройствам | Нужно загрузить конкретный USB и подтвердить сеть, консоль и постоянство после перезагрузки; слой тестируется без оборудования через [`tests/test-usb-os.sh`](tests/test-usb-os.sh) |
| Нет собственного релиза в этом репозитории | Overlay скачивается из [релизов Chase](https://github.com/iglm/chase/releases/tag/v0.54) |
| Ядро Rust на этапе 3 | Уже вышло из boot services: собственные аллокатор, экран GOP и клавиатура PS/2, проверено в QEMU набором после выхода; пока не запускает агента и не обещает дат |

---

## Карта двуязычной документации

Вся документация существует на испанском и английском, полное зеркало.

| Тема | Español | English |
|---|---|---|
| Видение: два пути, два издания | [docs/vision.md](docs/vision.md) | [docs/vision.en.md](docs/vision.en.md) |
| Архитектура и граница между младшими братьями | [docs/arquitectura.md](docs/arquitectura.md) | [docs/architecture.en.md](docs/architecture.en.md) |
| Руководство USB пошагово | [docs/guia-usb.md](docs/guia-usb.md) | [docs/usb-guide.en.md](docs/usb-guide.en.md) |
| Нативное ядро Rust | [docs/kernel-rust.md](docs/kernel-rust.md) | [docs/kernel-rust.en.md](docs/kernel-rust.en.md) |
| Live и ведомый установщик | [docs/live-e-instalador.md](docs/live-e-instalador.md) | [docs/live-and-installer.en.md](docs/live-and-installer.en.md) |
| Взаимосвязи экосистемы | [docs/interconexiones-ecosistema.md](docs/interconexiones-ecosistema.md) | [docs/ecosystem-interconnections.en.md](docs/ecosystem-interconnections.en.md) |
| Философия | [docs/filosofia.md](docs/filosofia.md) | [docs/filosofia.en.md](docs/filosofia.en.md) |
| Лицензии и монетизация | [docs/licencias-monetizacion.md](docs/licencias-monetizacion.md) | [docs/licensing-monetization.en.md](docs/licensing-monetization.en.md) |
| Шесть применённых стратегий | [docs/seis-estrategias-aplicadas.md](docs/seis-estrategias-aplicadas.md) | [docs/six-strategies-applied.en.md](docs/six-strategies-applied.en.md) |
| Применённое второе мнение Gemini | [docs/segunda-opinion-gemini-aplicada.md](docs/segunda-opinion-gemini-aplicada.md) | [docs/gemini-second-opinion-applied.en.md](docs/gemini-second-opinion-applied.en.md) |
| Chase как поставщик локальных моделей | [docs/chase-proveedor-modelos-locales.md](docs/chase-proveedor-modelos-locales.md) | [docs/chase-local-model-provider.en.md](docs/chase-local-model-provider.en.md) |
| Изменения | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.en.md](CHANGELOG.en.md) |
| Витрина (исходник) | [site/README.md](site/README.md) | [site/README.en.md](site/README.en.md) |

| Сообщество и проект | Ссылка |
|---|---|
| Как внести вклад | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Кодекс поведения | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| Безопасность | [SECURITY.md](SECURITY.md) |
| Поддержка | [SUPPORT.md](SUPPORT.md) |
| Уведомления третьих лиц | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) |
| Лицензия | [LICENSE](LICENSE) |

---

## Пожертвования

Если ChaseOS вам полезен, вы можете поддержать работу Lucas Mateo Tabares Franco:

- Binance Pay UID: `73300140`
- USDT (BEP20): `0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC: `16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX (Tron/TRC20, минимум >0,99 TRX): `TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

---

<div align="center">

**ChaseOS** · Автор: **Lucas Mateo Tabares Franco** · Лицензия [MIT](LICENSE)

[Витрина](https://chase.lucasmateo.cloud) · [Chase](https://github.com/iglm/chase) · [Релизы Chase](https://github.com/iglm/chase/releases/tag/v0.54)

*Chase действительно использует ИИ, чрезвычайно эффективно: локальные инструменты сначала, модель только когда нужно.*

</div>

---

<!-- m374-mapa-visual -->
## 🗺️ Визуальная карта репозитория

[![Last commit](https://img.shields.io/github/last-commit/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/commits) [![Repo size](https://img.shields.io/github/repo-size/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![Top language](https://img.shields.io/github/languages/top/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE) [![CI](https://github.com/iglm/chase-os/actions/workflows/ci.yml/badge.svg)](https://github.com/iglm/chase-os/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/releases/latest)

Эта карта суммирует только то, что репозиторий действительно содержит сегодня: 143 файлов в дереве, основной язык Shell и лицензию MIT. Значки выше — динамические значки GitHub (последний коммит, размер и язык), а не цифры, написанные вручную; если репозиторий изменится, значок изменится сам.

### Архитектура и поток одним взглядом

```mermaid
flowchart LR
  U["USB-накопитель или ISO"]
  B["Загрузка Alpine diskless в RAM"]
  CO["Консоль или лёгкий рабочий стол с Chase"]
  P["Сохранение в CHASEDATA"]
  K["Экспериментальное ядро Rust (kernel-rust/)"]
  D["Документация (docs/)"]
  U --> B
  B --> CO
  CO --> P
  P --> CO
  K --> B
  D --> U
```

| Что вы ищете | Где это | Как пользоваться / войти |
|---|---|---|
| Документация (docs/) | [`docs/`](docs/) | Откройте связанную папку или файл и следуйте его README или руководству. |
| Экспериментальное ядро Rust (kernel-rust/) | [`kernel-rust/`](kernel-rust/) | Откройте связанную папку или файл и следуйте его README или руководству. |
| Загрузка Alpine diskless в RAM | [`rootfs-desktop/`](rootfs-desktop/) | Откройте связанную папку или файл и следуйте его README или руководству. |
| Загрузка Alpine diskless в RAM | [`rootfs/`](rootfs/) | Откройте связанную папку или файл и следуйте его README или руководству. |
| Домашние скрипты (scripts/) | [`scripts/`](scripts/) | Откройте связанную папку или файл и следуйте его README или руководству. |
| Профиль автора | [`site/`](site/) | Откройте связанную папку или файл и следуйте его README или руководству. |
| Проверка и доказательства | [`tests/`](tests/) | Откройте связанную папку или файл и следуйте его README или руководству. |
| Шаблоны и инструменты | [`tools/`](tools/) | Откройте связанную папку или файл и следуйте его README или руководству. |

### Реальные формы, платформы и версии

| Форма / платформа | Где это | Честная заметка |
|---|---|---|
| ISO escritorio liviano v0.54 | [Release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) | Загрузка и заметки — на связанной странице releases. |
| ISO solo terminal v0.54 | [Release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) | Загрузка и заметки — на связанной странице releases. |
| Capa USB (chaseusb.apkovl) | [rootfs/](rootfs/) | Пошаговые подробности — в разделах выше этого README. |
| Kernel Rust experimental | [kernel-rust/](kernel-rust/) | Пошаговые подробности — в разделах выше этого README. |
| v0.54 · v0.52 · v0.49 · v0.39 | [Releases](https://github.com/iglm/chase-os/releases) | Загрузка и заметки — на связанной странице releases. |

Автор: **Lucas Mateo Tabares Franco** · Лицензия MIT · Репозиторий: [`iglm/chase-os`](https://github.com/iglm/chase-os)
