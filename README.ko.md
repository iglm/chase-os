<div align="center">

[Español](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md) · [हिन्दी](README.hi.md)

# 🐾 ChaseOS

### USB 속 미니 에이전트 운영체제: PC를 켜면 Chase가 이미 거기 있다

**RAM 속 Alpine Linux diskless + 콘솔 속 Chase + `CHASEDATA` 속 지속성, 내부 디스크에는 아무것도 설치하지 않음.**

[쇼케이스](https://chase.lucasmateo.cloud) · [Chase, 에이전트](https://github.com/iglm/chase)

[![Chase 릴리스](https://img.shields.io/badge/Chase-release%20m%C3%A1s%20reciente-2ea44f)](https://github.com/iglm/chase/releases/tag/v0.53)
[![MIT 라이선스](https://img.shields.io/badge/licencia-MIT-blue)](LICENSE)
[![쇼케이스](https://img.shields.io/badge/vitrina-chase.lucasmateo.cloud-orange)](https://chase.lucasmateo.cloud)

![부팅 아키텍처: USB, Alpine Linux, Chase, CHASEDATA 지속성](docs/assets/arquitectura-arranque.svg)

**저자: Lucas Mateo Tabares Franco · MIT 라이선스**

</div>

---

## ChaseOS가 무엇인가 (그리고 무엇이 아닌가)

**ChaseOS는 [Chase](https://github.com/iglm/chase)의 동생 저장소이다.** Chase는 여전히 에이전트이다: 단일하고 가벼운 Go 바이너리, 당신의 Markdown 뇌, 로컬 도구 먼저, 모델은 필요할 때만. ChaseOS는 그 구도를 바꾸지 않는다: x86_64 컴퓨터를 USB에서 부팅하고 Chase가 콘솔에 직접 나타나게 하는 최소 껍질일 뿐이며, 미니 에이전트 운영체제처럼 내부 디스크에는 아무것도 설치하지 않는다.

둘을 나누는 것은 의도적이다: 에이전트는 `iglm/chase`에서 진화하고 부팅, 지속성, 하드웨어 층은 여기서 진화하며, 운영체제 논리를 에이전트에 넣지 않고 에이전트 논리를 부팅에 넣지 않는다.

> **협상할 수 없는 진실: Chase는 확실히 AI를 쓴다, 극도로 효율적으로.** 잦은 일은 정확한 로컬 도구로 0 tokens에 해결한다; 모델은 언어나 판단을 보탤 때만 들어온다. 결코 «AI를 쓰지 않는다»고 말하지 않는다.

| 조각 | 저장소 | 유일한 책임 |
|---|---|---|
| **Chase** | [`iglm/chase`](https://github.com/iglm/chase) | 에이전트: 라우터, 메모리, 도구, 모델, 채널, 브레이크 |
| **ChaseOS** | `iglm/chase-os` (이 저장소) | USB 부팅: Alpine diskless, 콘솔, 네트워크, 지속성, 모드 |
| **Rust 커널** | [`kernel-rust/`](kernel-rust/) | 0에서 시작하는 네이티브 길, 펌웨어 없는 3단계: 자체 ExitBootServices, 할당자, GOP, PS/2, QEMU에서 검증 |
| **쇼케이스** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) ([`site/`](site/)) | 설치 프로그램, 저장소, 공개 프레젠테이션 |

---

## 다운로드와 설치

> **릴리스에 대한 정직함:** 이 저장소(`iglm/chase-os`)는 **자체 릴리스를 공개하지 않는다**. `chaseusb.apkovl.tar.gz` 층은 Chase의 각 릴리스 안에 실려 간다. ChaseOS 릴리스를 찾지 마라: 존재하지 않으며 이 README는 지어내지 않는다.

| 원하는 것 | 어디에 있는가 | 어떻게 |
|---|---|---|
| **USB 미니 운영체제 층** (`chaseusb.apkovl.tar.gz`) | [Chase 최신 릴리스](https://github.com/iglm/chase/releases/tag/v0.53) | 그 릴리스에서 내려받고 공개된 SHA-256을 검증한 뒤 [USB 안내](docs/guia-usb.md)를 따르라 |
| **휴대용 USB** (이미 켜진 Windows/Linux/macOS 안에서 실행) | Chase 릴리스 + [휴대용 USB 안내](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) | 런처를 두 번 클릭; 설정과 뇌는 USB에 남음 |
| **부팅 가능 USB를 단계별로 준비** | [docs/guia-usb.md](docs/guia-usb.md) | Alpine standard x86_64 + 루트 overlay + `CHASEDATA` 지속성 |
| **라이브로 시험하거나 Windows 옆에 설치** | [docs/live-e-instalador.md](docs/live-e-instalador.md) | `chase-install`이 감지하고 계획을 보여줌; Windows를 스스로 줄이는 일은 결코 없음 |
| **모든 설치 프로그램과 저장소를 한곳에** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) | 공개 쇼케이스 (소스는 [`site/`](site/)) |
| **층을 직접 빌드** | [`scripts/build-overlay.sh`](scripts/build-overlay.sh) | 아래 «층 빌드하기» 참조 |

### 6단계 부팅 (요약; 상세는 [USB 안내](docs/guia-usb.md))

1. 2 GB 이상 USB (문서를 저장한다면 8 GB). **준비하면 내용이 지워진다**: 먼저 백업.
2. Alpine Linux 공식 사이트에서 **standard x86_64** 이미지를 내려받고 체크섬을 검증하라.
3. FAT32 파티션에 Alpine 부팅 매체를 만들라 (`setup-bootable`이 공식 길).
4. [Chase 릴리스](https://github.com/iglm/chase/releases/tag/v0.53)의 `chaseusb.apkovl.tar.gz`를 부팅 파티션 루트에 복사하라. 이름이 중요하다: hostname은 `chaseusb`.
5. 지속성을 만들라: 정확히 `CHASEDATA`라고 라벨 붙인 두 번째 파티션(권장) 또는 부팅 파티션의 `ChaseUSB/` 폴더.
6. USB에서 부팅하라 (UEFI/BIOS 메뉴). 처음에는 Chase가 콘솔에서 `setup`을 열고 설정을 USB에 저장한다. 키를 채팅이나 저장소에 붙여넣지 마라.

## 📊 ChaseOS v0.53 및 Chase v0.53: 실제 버전, ISO 및 설치 파일

Data verified against the real releases on 2026-12-23: [ChaseOS v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) (2026-12-22) is the bootable ISO with Chase v0.53 preloaded on Alpine Linux 3.25.1; [Chase v0.53](https://github.com/iglm/chase/releases/tag/v0.53) (2026-12-22) is the newest standalone agent. They are different versions and are not mixed.

### Current versions compared

| Piece | Version and date | What it is | Where |
|---|---|---|---|
| **ChaseOS** | v0.53 · 2026-12-23 | Bootable Alpine diskless operating system with Chase v0.53 preloaded | [release v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) |
| **Chase** | v0.53 · 2026-12-23 | The lightweight personal agent (single Go binary) for your everyday system | [release v0.53](https://github.com/iglm/chase/releases/tag/v0.53) |

### ChaseOS v0.53 ISOs (real sizes)

| Edition | 파일(직접 다운로드) | 실제 크기 |
|---|---|---|
| Lightweight desktop (recommended) | [chaseos-0.53-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-x86_64.iso) | 744 488 960 B |
| SHA-256 of the desktop ISO | [chaseos-0.53-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-x86_64.iso.sha256) | 90 B |
| Terminal only (old PCs or little RAM) | [chaseos-0.53-terminal-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-terminal-x86_64.iso) | 638 582 784 B |
| SHA-256 of the terminal ISO | [chaseos-0.53-terminal-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-terminal-x86_64.iso.sha256) | 99 B |
| Machine-readable release manifest | [latest.json](https://github.com/iglm/chase-os/releases/download/v0.53/latest.json) | 1 698 B |

#### ⬇️ 어떤 파일을 다운로드할까요? VirtualBox는 Other Linux (64-bit)만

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

### 무엇을 원하나요? 어디에 있나요? 어떻게 사용하나요?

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

## 작동 방식

| 층 | 무엇을 하는가 |
|---|---|
| **Alpine Linux diskless** | USB에서 RAM으로 도는 최소 시스템; 내부 디스크는 건드리지 않음 |
| **Overlay `chaseusb.apkovl.tar.gz`** | Chase를 `/usr/local/bin/chase`에 놓고 tty1에서 열음; tty2/tty3은 구조용으로 남음 |
| **유선 네트워크 DHCP (`eth0`)** | 믿을 만한 길로 부팅 시 연결성 |
| **지속성 `CHASEDATA` / `ChaseUSB/`** | RAM 밖: 거기에 `config/chase.env`, `cerebro/`, 부팅 모드가 삶 |
| **Telegram 기본 안전** | `chat` 모드에서는 `standby`로 남아 다른 인스턴스의 메시지를 훔치지 않음; 명시적 `telegram` 모드만 bot의 유일한 활성 청취자 |

---

## 부팅 모드

![ChaseOS 모드: chat, telegram, desktop, scheduler, shell](docs/assets/modos.svg)

지속성 속 `chase-usb-mode.txt` 파일이 모드를 결정한다. 없으면 `chat`으로 만들어진다. 바꾸려면 다른 컴퓨터나 구조 콘솔에서 편집하고 재시작하라.

| 모드 | 결과 | Telegram |
|---|---|---|
| `chat` (기본) | tty1에 Chase가 있는 주 콘솔 | `standby`: 메시지를 훔치지 않음 |
| `telegram` | Chase가 유일한 활성 인스턴스로 bot을 들음 | 활성: 같은 bot을 듣는 서버/PC가 없을 때만 쓰라 |
| `desktop` | `chase desktop`의 로컬 인터페이스 | 설정에 따름; 브라우저 없이는 채팅이 믿을 만한 길 |
| `scheduler` | 안전한 작업 스케줄러만 | 채팅 청취 없음 |
| `shell` | 유지보수용 구조 콘솔 | 꺼짐 |

완전한 상세: [docs/arquitectura.md](docs/arquitectura.md).

---

## 오늘의 Alpine vs 내일의 Rust

![Chase 생태계: ChaseOS, Chase, 선택적 GemBridge, 쇼케이스](docs/assets/ecosistema.svg)

| | **Alpine 위 ChaseOS (오늘)** | **Rust 네이티브 ChaseOS (내일)** |
|---|---|---|
| 정직한 상태 | 현행 제품: USB 속 Alpine diskless + 콘솔/desktop 속 Chase | QEMU/OVMF에서 검증된 2단계: 단순 터미널 시스템, 실제 명령이 있는 `chase>` 프롬프트, 실제 메모리 맵 |
| 기반 | RAM 속 최소 Alpine Linux + apkovl overlay | [`kernel-rust/`](kernel-rust/)에서 0부터 만든 자체 커널, 외부 crates 0 |
| 에이전트 | Chase(Go)가 실제로 돎 | 아직 에이전트를 돌리지 않음 |
| 지속성 | `CHASEDATA` / `ChaseUSB/` | 검증된 디스크와 사용자 공간이 존재할 때 |
| Live와 설치 프로그램 | USB에서 Live + 계획과 브레이크가 있는 `chase-install` | 같은 경험 계약; 시험하기 전에 약속하지 않음 |
| 누구를 위해 | 오늘 x86_64 PC에서 쓰고 오래된 장비를 되살리기 | 단계마다 아래에 운영체제 없는 자체 기반을 구축하기 |

Alpine 길은 오늘 작동하는 제품이며 온전히 남는다; Rust 길은 그것을 늦추지 않고 병행해 태어난다. 상세: [docs/kernel-rust.md](docs/kernel-rust.md)와 [docs/vision.md](docs/vision.md).

---

## Live와 안내식 설치 프로그램

Linux를 설치할 때처럼: 디스크를 건드리지 않고 USB에서 라이브로 시험하고, 거기서 **Windows 바로 옆에 설치**(듀얼 부팅)하거나 **디스크 전체를 차지**한다. `chase-install`은 감지하고 계획을 보여주며 **Windows 파티션을 스스로 줄이는 일은 결코 없다**: Windows 옆에서는 할당되지 않은 빈 공간(최소 16 GB)에만 설치하고 필요하면 Windows 자체에서 볼륨을 줄이도록 안내한다. 항상 먼저 백업. 상세: [docs/live-e-instalador.md](docs/live-e-instalador.md).

---

## 층 빌드하기

[Chase 릴리스](https://github.com/iglm/chase/releases)에서 Linux x86_64 바이너리를 내려받고 공개된 SHA-256을 검증한 뒤:

```sh
sh scripts/build-overlay.sh /ruta/a/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

시험은 하드웨어 없이 모드, Telegram 역할, 지속성, apkovl 내용을 시뮬레이션한다. USB 준비와 부팅: [docs/guia-usb.md](docs/guia-usb.md).

---

## 정직한 한계

| 한계 | 실제로 무엇을 뜻하는가 |
|---|---|
| 오늘은 x86_64(Intel/AMD)만 | ARM, Raspberry Pi, Apple Silicon은 지금은 밖 |
| 유선 네트워크가 믿을 만한 길 | Wi-Fi는 칩에 달렸고 어떤 노트북에서도 약속하지 않음 |
| USB는 키를 `config/chase.env`에 저장 | 열쇠처럼 다루라: 암호화 백업, 잃으면 교체 |
| 장비별 실제 하드웨어 시험이 부족 | 구체적 USB를 부팅하고 재시작 뒤 네트워크, 콘솔, 지속성을 확인해야 함; 층은 [`tests/test-usb-os.sh`](tests/test-usb-os.sh)로 하드웨어 없이 시험됨 |
| 이 저장소에 자체 릴리스 없음 | overlay는 [Chase 릴리스](https://github.com/iglm/chase/releases/tag/v0.53)에서 내려받음 |
| Rust 커널 3단계 | 이미 boot services를 나왔음: 자체 할당자, GOP 화면, PS/2 키보드, 나온 뒤 타이핑으로 QEMU 검증; 아직 에이전트를 돌리지 않고 날짜도 약속하지 않음 |

---

## 이중 언어 문서 지도

모든 문서는 스페인어와 영어로 존재하며 완전한 거울이다.

| 주제 | Español | English |
|---|---|---|
| 비전: 두 길, 두 판 | [docs/vision.md](docs/vision.md) | [docs/vision.en.md](docs/vision.en.md) |
| 아키텍처와 동생들 사이 경계 | [docs/arquitectura.md](docs/arquitectura.md) | [docs/architecture.en.md](docs/architecture.en.md) |
| USB 단계별 안내 | [docs/guia-usb.md](docs/guia-usb.md) | [docs/usb-guide.en.md](docs/usb-guide.en.md) |
| 네이티브 Rust 커널 | [docs/kernel-rust.md](docs/kernel-rust.md) | [docs/kernel-rust.en.md](docs/kernel-rust.en.md) |
| Live와 안내식 설치 프로그램 | [docs/live-e-instalador.md](docs/live-e-instalador.md) | [docs/live-and-installer.en.md](docs/live-and-installer.en.md) |
| 생태계 상호연결 | [docs/interconexiones-ecosistema.md](docs/interconexiones-ecosistema.md) | [docs/ecosystem-interconnections.en.md](docs/ecosystem-interconnections.en.md) |
| 철학 | [docs/filosofia.md](docs/filosofia.md) | [docs/filosofia.en.md](docs/filosofia.en.md) |
| 라이선스와 수익화 | [docs/licencias-monetizacion.md](docs/licencias-monetizacion.md) | [docs/licensing-monetization.en.md](docs/licensing-monetization.en.md) |
| 적용한 여섯 전략 | [docs/seis-estrategias-aplicadas.md](docs/seis-estrategias-aplicadas.md) | [docs/six-strategies-applied.en.md](docs/six-strategies-applied.en.md) |
| 적용한 Gemini 두 번째 의견 | [docs/segunda-opinion-gemini-aplicada.md](docs/segunda-opinion-gemini-aplicada.md) | [docs/gemini-second-opinion-applied.en.md](docs/gemini-second-opinion-applied.en.md) |
| 로컬 모델 제공자로서 Chase | [docs/chase-proveedor-modelos-locales.md](docs/chase-proveedor-modelos-locales.md) | [docs/chase-local-model-provider.en.md](docs/chase-local-model-provider.en.md) |
| 변경 | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.en.md](CHANGELOG.en.md) |
| 쇼케이스 (소스) | [site/README.md](site/README.md) | [site/README.en.md](site/README.en.md) |

| 커뮤니티와 프로젝트 | 링크 |
|---|---|
| 기여 방법 | [CONTRIBUTING.md](CONTRIBUTING.md) |
| 행동 강령 | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| 보안 | [SECURITY.md](SECURITY.md) |
| 지원 | [SUPPORT.md](SUPPORT.md) |
| 제3자 고지 | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) |
| 라이선스 | [LICENSE](LICENSE) |

---

## 기부

ChaseOS가 쓸모 있다면 Lucas Mateo Tabares Franco의 작업을 후원할 수 있다:

- Binance Pay UID: `73300140`
- USDT (BEP20): `0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC: `16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX (Tron/TRC20, 최소 >0,99 TRX): `TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

---

<div align="center">

**ChaseOS** · 저자: **Lucas Mateo Tabares Franco** · 라이선스 [MIT](LICENSE)

[쇼케이스](https://chase.lucasmateo.cloud) · [Chase](https://github.com/iglm/chase) · [Chase 릴리스](https://github.com/iglm/chase/releases/tag/v0.53)

*Chase는 확실히 AI를 쓴다, 극도로 효율적으로: 로컬 도구 먼저, 모델은 필요할 때만.*

</div>

---

<!-- m374-mapa-visual -->
## 🗺️ 저장소 비주얼 맵

[![Last commit](https://img.shields.io/github/last-commit/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/commits) [![Repo size](https://img.shields.io/github/repo-size/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![Top language](https://img.shields.io/github/languages/top/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE) [![CI](https://github.com/iglm/chase-os/actions/workflows/ci.yml/badge.svg)](https://github.com/iglm/chase-os/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/releases/latest)

이 맵은 저장소가 오늘 실제로 담고 있는 것만 요약합니다: 트리의 파일 143개, 주 언어 Shell, 라이선스 MIT. 위 배지는 손으로 쓴 숫자가 아니라 GitHub 동적 배지(마지막 커밋, 크기, 언어)이며, 저장소가 바뀌면 배지도 자동으로 바뀝니다.

### 아키텍처와 흐름 한눈에 보기

```mermaid
flowchart LR
  U["USB 드라이브 또는 ISO"]
  B["Alpine 디스크리스 RAM 부팅"]
  CO["Chase 콘솔 또는 가벼운 데스크톱"]
  P["CHASEDATA 지속성"]
  K["실험적 Rust 커널(kernel-rust/)"]
  D["문서(docs/)"]
  U --> B
  B --> CO
  CO --> P
  P --> CO
  K --> B
  D --> U
```

| 찾는 것 | 어디에 있는지 | 사용법/들어가는 법 |
|---|---|---|
| 문서(docs/) | [`docs/`](docs/) | 링크된 폴더나 파일을 열고 그 README나 가이드를 따르세요. |
| 실험적 Rust 커널(kernel-rust/) | [`kernel-rust/`](kernel-rust/) | 링크된 폴더나 파일을 열고 그 README나 가이드를 따르세요. |
| Alpine 디스크리스 RAM 부팅 | [`rootfs-desktop/`](rootfs-desktop/) | 링크된 폴더나 파일을 열고 그 README나 가이드를 따르세요. |
| Alpine 디스크리스 RAM 부팅 | [`rootfs/`](rootfs/) | 링크된 폴더나 파일을 열고 그 README나 가이드를 따르세요. |
| 자체 스크립트(scripts/) | [`scripts/`](scripts/) | 링크된 폴더나 파일을 열고 그 README나 가이드를 따르세요. |
| 저자 프로필 | [`site/`](site/) | 링크된 폴더나 파일을 열고 그 README나 가이드를 따르세요. |
| 검증과 증거 | [`tests/`](tests/) | 링크된 폴더나 파일을 열고 그 README나 가이드를 따르세요. |
| 템플릿과 도구 | [`tools/`](tools/) | 링크된 폴더나 파일을 열고 그 README나 가이드를 따르세요. |

### 실제 형태, 플랫폼, 버전

| 형태/플랫폼 | 어디에 있는지 | 솔직한 메모 |
|---|---|---|
| ISO escritorio liviano v0.53 | [Release v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) | 링크된 releases 페이지에서 다운로드와 노트를 확인하세요. |
| ISO solo terminal v0.53 | [Release v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) | 링크된 releases 페이지에서 다운로드와 노트를 확인하세요. |
| Capa USB (chaseusb.apkovl) | [rootfs/](rootfs/) | 이 README 위쪽 섹션에 단계별 설명이 있습니다. |
| Kernel Rust experimental | [kernel-rust/](kernel-rust/) | 이 README 위쪽 섹션에 단계별 설명이 있습니다. |
| v0.53 · v0.52 · v0.49 · v0.39 | [Releases](https://github.com/iglm/chase-os/releases) | 링크된 releases 페이지에서 다운로드와 노트를 확인하세요. |

저자: **Lucas Mateo Tabares Franco** · 라이선스 MIT · 저장소: [`iglm/chase-os`](https://github.com/iglm/chase-os)
