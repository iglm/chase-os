<div align="center">

[Español](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md) · [हिन्दी](README.hi.md)

# 🐾 ChaseOS

### USB 上的迷你智能体操作系统：启动电脑，Chase 就在那里

**RAM 中的 Alpine Linux diskless + 控制台中的 Chase + `CHASEDATA` 中的持久化，不在内部磁盘上安装任何东西。**

[展厅](https://chase.lucasmateo.cloud) · [Chase，智能体](https://github.com/iglm/chase)

[![Chase release](https://img.shields.io/badge/Chase-release%20m%C3%A1s%20reciente-2ea44f)](https://github.com/iglm/chase/releases/tag/v0.54)
[![MIT 许可证](https://img.shields.io/badge/licencia-MIT-blue)](LICENSE)
[![展厅](https://img.shields.io/badge/vitrina-chase.lucasmateo.cloud-orange)](https://chase.lucasmateo.cloud)

![启动架构：USB、Alpine Linux、Chase 和 CHASEDATA 持久化](docs/assets/arquitectura-arranque.svg)

**作者：Lucas Mateo Tabares Franco · MIT 许可证**

</div>

---

## ChaseOS 是什么（以及不是什么）

**ChaseOS 是 [Chase](https://github.com/iglm/chase) 的小兄弟仓库。** Chase 仍然是智能体：单一的轻量 Go 二进制、你自己的 Markdown 大脑、本地工具优先、仅在需要时使用模型。ChaseOS 不改变这一格局：它只是最小的外壳，让 x86_64 电脑能从 USB 启动，Chase 直接出现在控制台中，如同一个迷你智能体操作系统，不在内部磁盘上安装任何东西。

将它们分开是刻意的：智能体在 `iglm/chase` 中演进，启动、持久化和硬件层在这里演进，不把操作系统逻辑塞进智能体，也不把智能体逻辑塞进启动过程。

> **不可谈判的真相：Chase 确实使用 AI，而且极其高效。** 常见任务用精确的本地工具以 0 tokens 解决；模型仅在能提供语言或判断之处介入。永不说「不使用 AI」。

| 部件 | 仓库 | 唯一职责 |
|---|---|---|
| **Chase** | [`iglm/chase`](https://github.com/iglm/chase) | 智能体：路由器、记忆、工具、模型、渠道、刹车 |
| **ChaseOS** | `iglm/chase-os`（本仓库） | USB 启动：Alpine diskless、控制台、网络、持久化、模式 |
| **Rust 内核** | [`kernel-rust/`](kernel-rust/) | 从零开始的原生路线，第 3 阶段无固件：自有的 ExitBootServices、分配器、GOP 和 PS/2，已在 QEMU 中验证 |
| **展厅** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud)（[`site/`](site/)） | 安装程序、仓库和公开呈现 |

---

## 下载与安装

> **关于 releases 的诚实说明：** 本仓库（`iglm/chase-os`）**不发布自己的 releases**。`chaseusb.apkovl.tar.gz` 层随 Chase 的每个 release 一起提供。不要寻找 ChaseOS 的 release：它不存在，本 README 也不虚构任何 release。

| 你想要什么 | 在哪里 | 如何 |
|---|---|---|
| **USB 迷你操作系统层**（`chaseusb.apkovl.tar.gz`） | [Chase 最新 release](https://github.com/iglm/chase/releases/tag/v0.54) | 从该 release 下载，验证其公布的 SHA-256，并遵循 [USB 指南](docs/guia-usb.md) |
| **便携 USB**（在已开机的 Windows/Linux/macOS 内运行） | Chase release + [便携 USB 指南](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) | 双击启动器；配置和大脑留在 USB 中 |
| **逐步准备可启动 USB** | [docs/guia-usb.md](docs/guia-usb.md) | Alpine standard x86_64 + 根目录 overlay + `CHASEDATA` 持久化 |
| **实时试用或与 Windows 并排安装** | [docs/live-e-instalador.md](docs/live-e-instalador.md) | `chase-install` 检测并展示计划；永不自行缩小 Windows |
| **所有安装程序和仓库集中一处** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) | 公开展厅（源在 [`site/`](site/)） |
| **自己构建该层** | [`scripts/build-overlay.sh`](scripts/build-overlay.sh) | 见下方「构建该层」 |

### 6 步启动（摘要；详情见 [USB 指南](docs/guia-usb.md)）

1. 2 GB 或更大的 USB（若保存文档则 8 GB）。**准备它会擦除其内容**：先备份。
2. 从 Alpine Linux 官方站点下载 **standard x86_64** 镜像并验证其校验和。
3. 在 FAT32 分区上创建 Alpine 可启动介质（`setup-bootable` 是官方路线）。
4. 将 [Chase release](https://github.com/iglm/chase/releases/tag/v0.54) 中的 `chaseusb.apkovl.tar.gz` 复制到启动分区的根目录。名称很重要：hostname 是 `chaseusb`。
5. 创建持久化：第二个分区，标签恰好为 `CHASEDATA`（推荐），或在启动分区中建 `ChaseUSB/` 文件夹。
6. 从 USB 启动（UEFI/BIOS 菜单）。第一次时，Chase 在控制台打开 `setup` 并将配置保存在 USB 中。不要把密钥粘贴到聊天或仓库中。

## 📊 ChaseOS v0.54 与 Chase v0.54：真实版本、ISO 与安装包

Data verified against the real releases on 2026-12-23: [ChaseOS v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) (2026-12-22) is the bootable ISO with Chase v0.54 preloaded on Alpine Linux 3.25.1; [Chase v0.54](https://github.com/iglm/chase/releases/tag/v0.54) (2026-12-22) is the newest standalone agent. They are different versions and are not mixed.

### Current versions compared

| Piece | Version and date | What it is | Where |
|---|---|---|---|
| **ChaseOS** | v0.54 · 2026-12-23 | Bootable Alpine diskless operating system with Chase v0.54 preloaded | [release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) |
| **Chase** | v0.54 · 2026-12-23 | The lightweight personal agent (single Go binary) for your everyday system | [release v0.54](https://github.com/iglm/chase/releases/tag/v0.54) |

### ChaseOS v0.54 ISOs (real sizes)

| Edition | 文件（直接下载） | 真实大小 |
|---|---|---|
| Lightweight desktop (recommended) | [chaseos-0.54-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-x86_64.iso) | 744 488 960 B |
| SHA-256 of the desktop ISO | [chaseos-0.54-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-x86_64.iso.sha256) | 90 B |
| Terminal only (old PCs or little RAM) | [chaseos-0.54-terminal-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-terminal-x86_64.iso) | 638 582 784 B |
| SHA-256 of the terminal ISO | [chaseos-0.54-terminal-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-terminal-x86_64.iso.sha256) | 99 B |
| Machine-readable release manifest | [latest.json](https://github.com/iglm/chase-os/releases/download/v0.54/latest.json) | 1 698 B |

#### ⬇️ 下载哪个文件？VirtualBox 只能用 Other Linux (64-bit)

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

### 你想要什么？在哪里？怎么用？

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

## 工作原理

| 层 | 做什么 |
|---|---|
| **Alpine Linux diskless** | 在 RAM 中从 USB 运行的最小系统；内部磁盘不受触碰 |
| **Overlay `chaseusb.apkovl.tar.gz`** | 将 Chase 放在 `/usr/local/bin/chase` 并在 tty1 打开它；tty2/tty3 留作救援 |
| **有线网络 DHCP（`eth0`）** | 启动时通过可靠路线联网 |
| **持久化 `CHASEDATA` / `ChaseUSB/`** | 在 RAM 之外：`config/chase.env`、`cerebro/` 和启动模式住在那里 |
| **Telegram 默认安全** | 在 `chat` 模式下保持 `standby`，不抢夺其他实例的消息；只有明确的 `telegram` 模式才是 bot 的唯一活跃监听者 |

---

## 启动模式

![ChaseOS 模式：chat、telegram、desktop、scheduler 和 shell](docs/assets/modos.svg)

持久化中的 `chase-usb-mode.txt` 文件决定模式。若不存在，则以 `chat` 创建。要更改它，从另一台电脑或救援控制台编辑它并重启。

| 模式 | 结果 | Telegram |
|---|---|---|
| `chat`（默认） | tty1 上带 Chase 的主控制台 | `standby`：不抢消息 |
| `telegram` | Chase 作为唯一活跃实例监听 bot | 活跃：仅当没有服务器/电脑监听同一 bot 时使用 |
| `desktop` | `chase desktop` 的本地界面 | 按配置；没有浏览器时聊天是可靠路线 |
| `scheduler` | 仅安全的任务调度器 | 无聊天监听 |
| `shell` | 维护用救援控制台 | 关闭 |

完整详情：[docs/arquitectura.md](docs/arquitectura.md)。

---

## 今天的 Alpine 对比明天的 Rust

![Chase 生态系统：ChaseOS、Chase、可选 GemBridge 和展厅](docs/assets/ecosistema.svg)

| | **Alpine 上的 ChaseOS（今天）** | **原生 Rust ChaseOS（明天）** |
|---|---|---|
| 诚实状态 | 现行产品：USB 上的 Alpine diskless + 控制台/desktop 中的 Chase | 第 2 阶段已在 QEMU/OVMF 验证：纯终端系统，带真实命令的 `chase>` 提示符，真实内存映射 |
| 基础 | RAM 中的最小 Alpine Linux + apkovl overlay | [`kernel-rust/`](kernel-rust/) 中从零开始的自有内核，零外部 crates |
| 智能体 | Chase（Go）真正在运行 | 尚未运行智能体 |
| 持久化 | `CHASEDATA` / `ChaseUSB/` | 当已验证的磁盘和用户空间存在时 |
| Live 与安装程序 | 从 USB live + 带计划和刹车的 `chase-install` | 相同的体验契约；在测试前不承诺 |
| 适合谁 | 今天在 x86_64 电脑上使用，让旧设备复活 | 逐步构建没有操作系统在下面的自有基础 |

Alpine 路线是今天能用的产品，保持完整；Rust 路线与之并行诞生，不拖慢它。详情：[docs/kernel-rust.md](docs/kernel-rust.md) 和 [docs/vision.md](docs/vision.md)。

---

## Live 与引导式安装程序

如同安装 Linux：从 USB 实时试用而不触碰磁盘，并从那里**紧挨 Windows 安装**（双启动）或**占用整块磁盘**。`chase-install` 检测、展示计划，并且**永不自行缩小 Windows 分区**：与 Windows 并排时仅安装在未分配的空闲空间（最少 16 GB），需要时引导从 Windows 本身缩小卷。始终先备份。详情：[docs/live-e-instalador.md](docs/live-e-instalador.md)。

---

## 构建该层

从 [Chase release](https://github.com/iglm/chase/releases) 下载 Linux x86_64 二进制，验证其公布的 SHA-256，然后：

```sh
sh scripts/build-overlay.sh /ruta/a/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

测试在没有硬件的情况下模拟模式、Telegram 角色、持久化和 apkovl 内容。准备 USB 并启动：[docs/guia-usb.md](docs/guia-usb.md)。

---

## 诚实的限制

| 限制 | 实际意味着什么 |
|---|---|
| 今天仅 x86_64（Intel/AMD） | ARM、Raspberry Pi 和 Apple Silicon 目前不在范围内 |
| 有线网络是可靠路线 | Wi-Fi 取决于芯片，不承诺在任何笔记本上都能用 |
| USB 将密钥保存在 `config/chase.env` | 把它当钥匙对待：加密备份，丢失则轮换 |
| 缺少逐台真实硬件测试 | 需要启动一支具体的 USB 并在重启后确认网络、控制台和持久化；该层用 [`tests/test-usb-os.sh`](tests/test-usb-os.sh) 在无硬件下测试 |
| 本仓库没有自己的 release | overlay 从 [Chase releases](https://github.com/iglm/chase/releases/tag/v0.54) 下载 |
| Rust 内核第 3 阶段 | 已退出 boot services：自有分配器、GOP 屏幕和 PS/2 键盘，已在 QEMU 中通过退出后打字验证；尚未运行智能体，也不承诺日期 |

---

## 双语文档地图

所有文档都有西班牙语和英语版本，完整镜像。

| 主题 | Español | English |
|---|---|---|
| 愿景：两条道路，两个版本 | [docs/vision.md](docs/vision.md) | [docs/vision.en.md](docs/vision.en.md) |
| 架构与小兄弟之间的边界 | [docs/arquitectura.md](docs/arquitectura.md) | [docs/architecture.en.md](docs/architecture.en.md) |
| USB 分步指南 | [docs/guia-usb.md](docs/guia-usb.md) | [docs/usb-guide.en.md](docs/usb-guide.en.md) |
| 原生 Rust 内核 | [docs/kernel-rust.md](docs/kernel-rust.md) | [docs/kernel-rust.en.md](docs/kernel-rust.en.md) |
| Live 与引导式安装程序 | [docs/live-e-instalador.md](docs/live-e-instalador.md) | [docs/live-and-installer.en.md](docs/live-and-installer.en.md) |
| 生态系统互连 | [docs/interconexiones-ecosistema.md](docs/interconexiones-ecosistema.md) | [docs/ecosystem-interconnections.en.md](docs/ecosystem-interconnections.en.md) |
| 哲学 | [docs/filosofia.md](docs/filosofia.md) | [docs/filosofia.en.md](docs/filosofia.en.md) |
| 许可证与变现 | [docs/licencias-monetizacion.md](docs/licencias-monetizacion.md) | [docs/licensing-monetization.en.md](docs/licensing-monetization.en.md) |
| 应用的六项策略 | [docs/seis-estrategias-aplicadas.md](docs/seis-estrategias-aplicadas.md) | [docs/six-strategies-applied.en.md](docs/six-strategies-applied.en.md) |
| 应用的 Gemini 第二意见 | [docs/segunda-opinion-gemini-aplicada.md](docs/segunda-opinion-gemini-aplicada.md) | [docs/gemini-second-opinion-applied.en.md](docs/gemini-second-opinion-applied.en.md) |
| Chase 作为本地模型提供者 | [docs/chase-proveedor-modelos-locales.md](docs/chase-proveedor-modelos-locales.md) | [docs/chase-local-model-provider.en.md](docs/chase-local-model-provider.en.md) |
| 变更 | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.en.md](CHANGELOG.en.md) |
| 展厅（源） | [site/README.md](site/README.md) | [site/README.en.md](site/README.en.md) |

| 社区与项目 | 链接 |
|---|---|
| 如何贡献 | [CONTRIBUTING.md](CONTRIBUTING.md) |
| 行为准则 | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| 安全 | [SECURITY.md](SECURITY.md) |
| 支持 | [SUPPORT.md](SUPPORT.md) |
| 第三方声明 | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) |
| 许可证 | [LICENSE](LICENSE) |

---

## 捐赠

如果 ChaseOS 对你有用，你可以支持 Lucas Mateo Tabares Franco 的工作：

- Binance Pay UID：`73300140`
- USDT（BEP20）：`0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC：`16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX（Tron/TRC20，最低 >0,99 TRX）：`TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

---

<div align="center">

**ChaseOS** · 作者：**Lucas Mateo Tabares Franco** · [MIT](LICENSE) 许可证

[展厅](https://chase.lucasmateo.cloud) · [Chase](https://github.com/iglm/chase) · [Chase releases](https://github.com/iglm/chase/releases/tag/v0.54)

*Chase 确实使用 AI，而且极其高效：本地工具优先，仅在需要时使用模型。*

</div>

---

<!-- m374-mapa-visual -->
## 🗺️ 仓库可视化地图

[![Last commit](https://img.shields.io/github/last-commit/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/commits) [![Repo size](https://img.shields.io/github/repo-size/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![Top language](https://img.shields.io/github/languages/top/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE) [![CI](https://github.com/iglm/chase-os/actions/workflows/ci.yml/badge.svg)](https://github.com/iglm/chase-os/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/releases/latest)

这张地图只总结仓库今天真实包含的内容：树中 143 个文件、主要语言 Shell、许可证 MIT。上方徽章是 GitHub 动态徽章（最后提交、大小和语言），不是手写数字；仓库变化时徽章会自动变化。

### 架构与流程一览

```mermaid
flowchart LR
  U["U 盘或刻录的 ISO"]
  B["Alpine 无盘 RAM 启动"]
  CO["带 Chase 的控制台或轻量桌面"]
  P["CHASEDATA 持久化"]
  K["实验性 Rust 内核（kernel-rust/）"]
  D["文档（docs/）"]
  U --> B
  B --> CO
  CO --> P
  P --> CO
  K --> B
  D --> U
```

| 你想找什么 | 在哪里 | 如何使用／进入 |
|---|---|---|
| 文档（docs/） | [`docs/`](docs/) | 打开链接的文件夹或文件，并按其 README 或指南操作。 |
| 实验性 Rust 内核（kernel-rust/） | [`kernel-rust/`](kernel-rust/) | 打开链接的文件夹或文件，并按其 README 或指南操作。 |
| Alpine 无盘 RAM 启动 | [`rootfs-desktop/`](rootfs-desktop/) | 打开链接的文件夹或文件，并按其 README 或指南操作。 |
| Alpine 无盘 RAM 启动 | [`rootfs/`](rootfs/) | 打开链接的文件夹或文件，并按其 README 或指南操作。 |
| 本项目脚本（scripts/） | [`scripts/`](scripts/) | 打开链接的文件夹或文件，并按其 README 或指南操作。 |
| 作者主页 | [`site/`](site/) | 打开链接的文件夹或文件，并按其 README 或指南操作。 |
| 验证与证据 | [`tests/`](tests/) | 打开链接的文件夹或文件，并按其 README 或指南操作。 |
| 模板与工具 | [`tools/`](tools/) | 打开链接的文件夹或文件，并按其 README 或指南操作。 |

### 真实的形态、平台与版本

| 形态／平台 | 在哪里 | 诚实说明 |
|---|---|---|
| ISO escritorio liviano v0.54 | [Release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) | 在链接的 releases 页面下载并查看说明。 |
| ISO solo terminal v0.54 | [Release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) | 在链接的 releases 页面下载并查看说明。 |
| Capa USB (chaseusb.apkovl) | [rootfs/](rootfs/) | 本 README 上方章节有逐步详情。 |
| Kernel Rust experimental | [kernel-rust/](kernel-rust/) | 本 README 上方章节有逐步详情。 |
| v0.54 · v0.52 · v0.49 · v0.39 | [Releases](https://github.com/iglm/chase-os/releases) | 在链接的 releases 页面下载并查看说明。 |

作者：**Lucas Mateo Tabares Franco** · 许可证 MIT · 仓库：[`iglm/chase-os`](https://github.com/iglm/chase-os)
