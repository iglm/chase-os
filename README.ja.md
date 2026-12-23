<div align="center">

[Español](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md) · [हिन्दी](README.hi.md)

# 🐾 ChaseOS

### USB上のミニ・エージェントOS：PCを起動すればChaseがすでにいる

**RAM上のAlpine Linux diskless＋コンソールのChase＋`CHASEDATA`の永続化。内部ディスクには何もインストールしない。**

[ショーケース](https://chase.lucasmateo.cloud) · [Chase、エージェント](https://github.com/iglm/chase)

[![Chaseリリース](https://img.shields.io/badge/Chase-release%20m%C3%A1s%20reciente-2ea44f)](https://github.com/iglm/chase/releases/tag/v0.53)
[![MITライセンス](https://img.shields.io/badge/licencia-MIT-blue)](LICENSE)
[![ショーケース](https://img.shields.io/badge/vitrina-chase.lucasmateo.cloud-orange)](https://chase.lucasmateo.cloud)

![起動アーキテクチャ：USB、Alpine Linux、Chase、CHASEDATA永続化](docs/assets/arquitectura-arranque.svg)

**著者：Lucas Mateo Tabares Franco · MITライセンス**

</div>

---

## ChaseOSとは何か（そして何でないか）

**ChaseOSは[Chase](https://github.com/iglm/chase)の弟分リポジトリである。**Chaseはエージェントのままである：単一で軽量なGoバイナリ、あなたのMarkdownの脳、ローカルツール優先、モデルは必要なときだけ。ChaseOSはその構図を変えない：x86_64コンピュータをUSBから起動し、Chaseがコンソールに直接現れるようにする最小の殻にすぎない。ミニ・エージェントOSのように、内部ディスクには何もインストールしない。

分けるのは意図的である：エージェントは`iglm/chase`で進化し、起動・永続化・ハードウェアの層はここで進化する。OSの論理をエージェントに入れず、エージェントの論理を起動に入れない。

> **交渉できない真実：Chaseは確かにAIを使う。しかも極めて効率的に。**頻繁なことは正確なローカルツールで0 tokensで解決する；モデルは言語や判断をもたらすところにだけ入る。「AIを使わない」とは決して言わない。

| 部品 | リポジトリ | 唯一の責任 |
|---|---|---|
| **Chase** | [`iglm/chase`](https://github.com/iglm/chase) | エージェント：ルーター、記憶、ツール、モデル、チャネル、ブレーキ |
| **ChaseOS** | `iglm/chase-os`（このリポジトリ） | USB起動：Alpine diskless、コンソール、ネットワーク、永続化、モード |
| **Rustカーネル** | [`kernel-rust/`](kernel-rust/) | ゼロからのネイティブ経路、ファームウェアなしの第3段階：自前のExitBootServices、アロケータ、GOP、PS/2、QEMUで検証済み |
| **ショーケース** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud)（[`site/`](site/)） | インストーラ、リポジトリ、公開プレゼンテーション |

---

## ダウンロードとインストール

> **リリースについての正直さ：**このリポジトリ（`iglm/chase-os`）は**自前のリリースを公開しない**。`chaseusb.apkovl.tar.gz`層はChaseの各リリースの中を旅する。ChaseOSのリリースを探さないこと：存在しないし、このREADMEは捏造しない。

| 欲しいもの | どこにあるか | どうするか |
|---|---|---|
| **USBミニOS層**（`chaseusb.apkovl.tar.gz`） | [Chase最新リリース](https://github.com/iglm/chase/releases/tag/v0.53) | そのリリースからダウンロードし、公開SHA-256を検証し、[USBガイド](docs/guia-usb.md)に従う |
| **ポータブルUSB**（すでに起動したWindows/Linux/macOSの中で動く） | Chaseリリース＋[ポータブルUSBガイド](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) | ランチャーをダブルクリック；設定と脳はUSBに残る |
| **起動可能USBを段階的に準備** | [docs/guia-usb.md](docs/guia-usb.md) | Alpine standard x86_64＋ルートのoverlay＋`CHASEDATA`永続化 |
| **ライブで試す、またはWindowsの隣にインストール** | [docs/live-e-instalador.md](docs/live-e-instalador.md) | `chase-install`が検出して計画を示す；Windowsを自ら縮小することは決してない |
| **すべてのインストーラとリポジトリを一か所に** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) | 公開ショーケース（ソースは[`site/`](site/)） |
| **層を自分で構築** | [`scripts/build-overlay.sh`](scripts/build-overlay.sh) | 下の「層を構築する」参照 |

### 6ステップ起動（要約；詳細は[USBガイド](docs/guia-usb.md)）

1. 2 GB以上のUSB（文書を保存するなら8 GB）。**準備すると内容が消える**：まずバックアップ。
2. Alpine Linuxの**standard x86_64**イメージを公式サイトからダウンロードし、チェックサムを検証する。
3. FAT32パーティションにAlpineの起動メディアを作る（`setup-bootable`が公式経路）。
4. [Chaseリリース](https://github.com/iglm/chase/releases/tag/v0.53)の`chaseusb.apkovl.tar.gz`を起動パーティションのルートにコピーする。名前が重要：hostnameは`chaseusb`。
5. 永続化を作る：正確に`CHASEDATA`とラベル付けした第2パーティション（推奨）、または起動パーティションの`ChaseUSB/`フォルダ。
6. USBから起動する（UEFI/BIOSメニュー）。初回、Chaseはコンソールで`setup`を開き、設定をUSBに保存する。鍵をチャットやリポジトリに貼らないこと。

## 📊 ChaseOS v0.53 と Chase v0.53：実際のバージョン、ISO、インストーラー

Data verified against the real releases on 2026-12-23: [ChaseOS v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) (2026-12-22) is the bootable ISO with Chase v0.53 preloaded on Alpine Linux 3.25.1; [Chase v0.53](https://github.com/iglm/chase/releases/tag/v0.53) (2026-12-22) is the newest standalone agent. They are different versions and are not mixed.

### Current versions compared

| Piece | Version and date | What it is | Where |
|---|---|---|---|
| **ChaseOS** | v0.53 · 2026-12-23 | Bootable Alpine diskless operating system with Chase v0.53 preloaded | [release v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) |
| **Chase** | v0.53 · 2026-12-23 | The lightweight personal agent (single Go binary) for your everyday system | [release v0.53](https://github.com/iglm/chase/releases/tag/v0.53) |

### ChaseOS v0.53 ISOs (real sizes)

| Edition | ファイル（直接ダウンロード） | 実際のサイズ |
|---|---|---|
| Lightweight desktop (recommended) | [chaseos-0.53-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-x86_64.iso) | 744 488 960 B |
| SHA-256 of the desktop ISO | [chaseos-0.53-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-x86_64.iso.sha256) | 90 B |
| Terminal only (old PCs or little RAM) | [chaseos-0.53-terminal-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-terminal-x86_64.iso) | 638 582 784 B |
| SHA-256 of the terminal ISO | [chaseos-0.53-terminal-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.53/chaseos-0.53-terminal-x86_64.iso.sha256) | 99 B |
| Machine-readable release manifest | [latest.json](https://github.com/iglm/chase-os/releases/download/v0.53/latest.json) | 1 698 B |

#### ⬇️ どのファイルをダウンロード？VirtualBox は Other Linux (64-bit) のみ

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

### 何が欲しい？ どこにある？ どう使う？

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

## 仕組み

| 層 | 何をするか |
|---|---|
| **Alpine Linux diskless** | USBからRAMで動く最小システム；内部ディスクには触れない |
| **Overlay `chaseusb.apkovl.tar.gz`** | Chaseを`/usr/local/bin/chase`に置きtty1で開く；tty2/tty3は救助用に残る |
| **有線ネットワークDHCP（`eth0`）** | 信頼できる経路で起動時の接続性 |
| **永続化`CHASEDATA` / `ChaseUSB/`** | RAMの外：そこに`config/chase.env`、`cerebro/`、起動モードが住む |
| **Telegramはデフォルトで安全** | `chat`モードでは`standby`に留まり他インスタンスのメッセージを盗まない；明示的な`telegram`モードだけがbotの唯一のアクティブなリスナー |

---

## 起動モード

![ChaseOSのモード：chat、telegram、desktop、scheduler、shell](docs/assets/modos.svg)

永続化の中の`chase-usb-mode.txt`ファイルがモードを決める。存在しなければ`chat`で作られる。変えるには、別のコンピュータか救助コンソールから編集して再起動する。

| モード | 結果 | Telegram |
|---|---|---|
| `chat`（デフォルト） | tty1にChaseのある主コンソール | `standby`：メッセージを盗まない |
| `telegram` | Chaseが唯一のアクティブインスタンスとしてbotを聞く | アクティブ：同じbotを聞くサーバ/PCがないときだけ使う |
| `desktop` | `chase desktop`のローカル界面 | 設定による；ブラウザなしではチャットが信頼できる経路 |
| `scheduler` | 安全なタスクスケジューラのみ | チャットを聞かない |
| `shell` | メンテナンス用救助コンソール | オフ |

完全な詳細：[docs/arquitectura.md](docs/arquitectura.md)。

---

## 今日のAlpine vs 明日のRust

![Chaseエコシステム：ChaseOS、Chase、任意のGemBridge、ショーケース](docs/assets/ecosistema.svg)

| | **Alpine上のChaseOS（今日）** | **RustネイティブChaseOS（明日）** |
|---|---|---|
| 正直な状態 | 現行製品：USB上のAlpine diskless＋コンソール/desktopのChase | QEMU/OVMFで検証済みの第2段階：単なるターミナルシステム、実コマンド付き`chase>`プロンプト、実メモリマップ |
| 基盤 | RAMの最小Alpine Linux＋apkovl overlay | [`kernel-rust/`](kernel-rust/)でゼロからの自前カーネル、外部cratesゼロ |
| エージェント | Chase（Go）が本当に動いている | まだエージェントを動かさない |
| 永続化 | `CHASEDATA` / `ChaseUSB/` | 検証済みディスクとユーザ空間が存在するとき |
| Liveとインストーラ | USBからLive＋計画とブレーキ付き`chase-install` | 同じ体験契約；テスト前に約束しない |
| 誰のため | 今日x86_64 PCで使い、古い機器を蘇らせる | 段階ごとに、下にOSのない自前の基盤を構築する |

Alpine経路は今日動く製品で無傷に残る；Rust経路はそれを止めずに並行して生まれる。詳細：[docs/kernel-rust.md](docs/kernel-rust.md)と[docs/vision.md](docs/vision.md)。

---

## Liveとガイド付きインストーラ

Linuxをインストールするときのように：ディスクに触れずUSBからライブで試し、そこから**Windowsのすぐ隣にインストール**（デュアルブート）するか**ディスク全体を取る**。`chase-install`は検出して計画を示し、**Windowsパーティションを自ら縮小することは決してない**：Windowsの隣では未割り当ての空き容量（最小16 GB）にのみインストールし、必要ならWindows自体からボリュームを縮小するよう案内する。常にまずバックアップ。詳細：[docs/live-e-instalador.md](docs/live-e-instalador.md)。

---

## 層を構築する

[Chaseリリース](https://github.com/iglm/chase/releases)からLinux x86_64バイナリをダウンロードし、公開SHA-256を検証して：

```sh
sh scripts/build-overlay.sh /ruta/a/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

テストはハードウェアなしにモード、Telegramの役割、永続化、apkovlの内容をシミュレートする。USBを準備して起動：[docs/guia-usb.md](docs/guia-usb.md)。

---

## 正直な限界

| 限界 | 実際には何を意味するか |
|---|---|
| 今日はx86_64（Intel/AMD）のみ | ARM、Raspberry Pi、Apple Siliconは今のところ対象外 |
| 有線ネットワークが信頼できる経路 | Wi-Fiはチップ次第で、どのノートPCでも約束しない |
| USBは鍵を`config/chase.env`に保存する | 鍵として扱うこと：暗号化バックアップ、失くしたらローテーション |
| 機器ごとの実ハードウェアテストが不足 | 具体的なUSBを起動し、再起動後にネットワーク、コンソール、永続化を確認する必要がある；層は[`tests/test-usb-os.sh`](tests/test-usb-os.sh)でハードウェアなしにテストされる |
| このリポジトリに自前リリースなし | overlayは[Chaseリリース](https://github.com/iglm/chase/releases/tag/v0.53)からダウンロードする |
| Rustカーネル第3段階 | すでにboot servicesを出た：自前アロケータ、GOP画面、PS/2キーボード、退出後のタイピングでQEMU検証済み；まだエージェントを動かさず、日付も約束しない |

---

## バイリンガル文書マップ

すべての文書はスペイン語と英語で存在し、完全なミラーである。

| テーマ | Español | English |
|---|---|---|
| ビジョン：2つの道、2つの版 | [docs/vision.md](docs/vision.md) | [docs/vision.en.md](docs/vision.en.md) |
| アーキテクチャと弟分同士の境界 | [docs/arquitectura.md](docs/arquitectura.md) | [docs/architecture.en.md](docs/architecture.en.md) |
| USBステップバイステップガイド | [docs/guia-usb.md](docs/guia-usb.md) | [docs/usb-guide.en.md](docs/usb-guide.en.md) |
| ネイティブRustカーネル | [docs/kernel-rust.md](docs/kernel-rust.md) | [docs/kernel-rust.en.md](docs/kernel-rust.en.md) |
| Liveとガイド付きインストーラ | [docs/live-e-instalador.md](docs/live-e-instalador.md) | [docs/live-and-installer.en.md](docs/live-and-installer.en.md) |
| エコシステムの相互接続 | [docs/interconexiones-ecosistema.md](docs/interconexiones-ecosistema.md) | [docs/ecosystem-interconnections.en.md](docs/ecosystem-interconnections.en.md) |
| 哲学 | [docs/filosofia.md](docs/filosofia.md) | [docs/filosofia.en.md](docs/filosofia.en.md) |
| ライセンスとマネタイズ | [docs/licencias-monetizacion.md](docs/licencias-monetizacion.md) | [docs/licensing-monetization.en.md](docs/licensing-monetization.en.md) |
| 適用した6つの戦略 | [docs/seis-estrategias-aplicadas.md](docs/seis-estrategias-aplicadas.md) | [docs/six-strategies-applied.en.md](docs/six-strategies-applied.en.md) |
| 適用したGeminiの第二意見 | [docs/segunda-opinion-gemini-aplicada.md](docs/segunda-opinion-gemini-aplicada.md) | [docs/gemini-second-opinion-applied.en.md](docs/gemini-second-opinion-applied.en.md) |
| ローカルモデル提供者としてのChase | [docs/chase-proveedor-modelos-locales.md](docs/chase-proveedor-modelos-locales.md) | [docs/chase-local-model-provider.en.md](docs/chase-local-model-provider.en.md) |
| 変更 | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.en.md](CHANGELOG.en.md) |
| ショーケース（ソース） | [site/README.md](site/README.md) | [site/README.en.md](site/README.en.md) |

| コミュニティとプロジェクト | リンク |
|---|---|
| 貢献の仕方 | [CONTRIBUTING.md](CONTRIBUTING.md) |
| 行動規範 | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| セキュリティ | [SECURITY.md](SECURITY.md) |
| サポート | [SUPPORT.md](SUPPORT.md) |
| 第三者通知 | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) |
| ライセンス | [LICENSE](LICENSE) |

---

## 寄付

ChaseOSが役立つなら、Lucas Mateo Tabares Francoの仕事を支援できます：

- Binance Pay UID：`73300140`
- USDT（BEP20）：`0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC：`16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX（Tron/TRC20、最小 >0,99 TRX）：`TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

---

<div align="center">

**ChaseOS** · 著者：**Lucas Mateo Tabares Franco** · ライセンス[MIT](LICENSE)

[ショーケース](https://chase.lucasmateo.cloud) · [Chase](https://github.com/iglm/chase) · [Chaseリリース](https://github.com/iglm/chase/releases/tag/v0.53)

*Chaseは確かにAIを使う。しかも極めて効率的に：ローカルツール優先、モデルは必要なときだけ。*

</div>

---

<!-- m374-mapa-visual -->
## 🗺️ リポジトリのビジュアルマップ

[![Last commit](https://img.shields.io/github/last-commit/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/commits) [![Repo size](https://img.shields.io/github/repo-size/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![Top language](https://img.shields.io/github/languages/top/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE) [![CI](https://github.com/iglm/chase-os/actions/workflows/ci.yml/badge.svg)](https://github.com/iglm/chase-os/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/releases/latest)

このマップは、リポジトリが今日実際に含むものだけをまとめます：ツリー内の 143 ファイル、主言語 Shell、ライセンス MIT。上のバッジはGitHubの動的バッジ（最終コミット、サイズ、言語）で、手書きの数字ではありません。リポジトリが変わればバッジも自動で変わります。

### アーキテクチャと流れの概要

```mermaid
flowchart LR
  U["USBメモリまたはISO"]
  B["AlpineディスクレスRAM起動"]
  CO["Chase付きコンソール／軽量デスクトップ"]
  P["CHASEDATAへの永続化"]
  K["実験的Rustカーネル（kernel-rust/）"]
  D["ドキュメント（docs/）"]
  U --> B
  B --> CO
  CO --> P
  P --> CO
  K --> B
  D --> U
```

| 探しているもの | どこにあるか | 使い方／入り方 |
|---|---|---|
| ドキュメント（docs/） | [`docs/`](docs/) | リンク先のフォルダやファイルを開き、そのREADMEやガイドに従ってください。 |
| 実験的Rustカーネル（kernel-rust/） | [`kernel-rust/`](kernel-rust/) | リンク先のフォルダやファイルを開き、そのREADMEやガイドに従ってください。 |
| AlpineディスクレスRAM起動 | [`rootfs-desktop/`](rootfs-desktop/) | リンク先のフォルダやファイルを開き、そのREADMEやガイドに従ってください。 |
| AlpineディスクレスRAM起動 | [`rootfs/`](rootfs/) | リンク先のフォルダやファイルを開き、そのREADMEやガイドに従ってください。 |
| 自前スクリプト（scripts/） | [`scripts/`](scripts/) | リンク先のフォルダやファイルを開き、そのREADMEやガイドに従ってください。 |
| 著者プロフィール | [`site/`](site/) | リンク先のフォルダやファイルを開き、そのREADMEやガイドに従ってください。 |
| 検証と証拠 | [`tests/`](tests/) | リンク先のフォルダやファイルを開き、そのREADMEやガイドに従ってください。 |
| テンプレートとツール | [`tools/`](tools/) | リンク先のフォルダやファイルを開き、そのREADMEやガイドに従ってください。 |

### 実際の形態・プラットフォーム・バージョン

| 形態／プラットフォーム | どこにあるか | 正直な注記 |
|---|---|---|
| ISO escritorio liviano v0.53 | [Release v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) | リンク先のreleasesページでダウンロードと注記を確認してください。 |
| ISO solo terminal v0.53 | [Release v0.53](https://github.com/iglm/chase-os/releases/tag/v0.53) | リンク先のreleasesページでダウンロードと注記を確認してください。 |
| Capa USB (chaseusb.apkovl) | [rootfs/](rootfs/) | このREADMEの上のセクションに手順の詳細があります。 |
| Kernel Rust experimental | [kernel-rust/](kernel-rust/) | このREADMEの上のセクションに手順の詳細があります。 |
| v0.53 · v0.52 · v0.49 · v0.39 | [Releases](https://github.com/iglm/chase-os/releases) | リンク先のreleasesページでダウンロードと注記を確認してください。 |

著者：**Lucas Mateo Tabares Franco** · ライセンス MIT · リポジトリ：[`iglm/chase-os`](https://github.com/iglm/chase-os)
