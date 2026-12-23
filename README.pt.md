<div align="center">

[Español](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md) · [हिन्दी](README.hi.md)

# 🐾 ChaseOS

### Mini sistema operacional agente em USB: liga o PC e o Chase já está lá

**Alpine Linux diskless em RAM + Chase no console + persistência em `CHASEDATA`, sem instalar nada no disco interno.**

[Vitrine](https://chase.lucasmateo.cloud) · [Chase, o agente](https://github.com/iglm/chase)

[![Release do Chase](https://img.shields.io/badge/Chase-release%20m%C3%A1s%20reciente-2ea44f)](https://github.com/iglm/chase/releases/tag/v0.54)
[![Licença MIT](https://img.shields.io/badge/licencia-MIT-blue)](LICENSE)
[![Vitrine](https://img.shields.io/badge/vitrina-chase.lucasmateo.cloud-orange)](https://chase.lucasmateo.cloud)

![Arquitetura de arranque: USB, Alpine Linux, Chase e persistência CHASEDATA](docs/assets/arquitectura-arranque.svg)

**Autor: Lucas Mateo Tabares Franco · Licença MIT**

</div>

---

## O que é o ChaseOS (e o que não é)

**O ChaseOS é o repositório irmãozinho do [Chase](https://github.com/iglm/chase).** O Chase continua sendo o agente: binário Go único, leve, cérebro Markdown seu, ferramentas locais primeiro e modelo só quando faz falta. O ChaseOS não muda esse esquema: é só a casca mínima que permite arrancar um computador x86_64 a partir de um USB e que o Chase apareça diretamente no console, como um mini sistema operacional agente, sem instalar nada no disco interno.

Separá-los é deliberado: o agente evolui em `iglm/chase` e a camada de arranque, persistência e hardware evolui aqui, sem meter lógica de sistema operacional dentro do agente nem lógica de agente dentro do arranque.

> **A verdade que não se negocia: o Chase sim usa IA, extremamente eficientemente.** O frequente resolve-se com ferramentas locais exatas a 0 tokens; o modelo entra só onde aporta linguagem ou juízo. Nunca se diz «não usa IA».

| Peça | Repo | Responsabilidade única |
|---|---|---|
| **Chase** | [`iglm/chase`](https://github.com/iglm/chase) | O agente: router, memória, ferramentas, modelos, canais, freios |
| **ChaseOS** | `iglm/chase-os` (este repo) | Arranque USB: Alpine diskless, console, rede, persistência, modo |
| **Kernel Rust** | [`kernel-rust/`](kernel-rust/) | Via nativa desde zero, etapa 3 sem firmware: ExitBootServices, alocador, GOP e PS/2 próprios, verificada em QEMU |
| **Vitrine** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) ([`site/`](site/)) | Instaladores, repos e apresentação pública |

---

## Baixar e instalar

> **Honestidade de releases:** este repo (`iglm/chase-os`) **não publica releases próprias**. A camada `chaseusb.apkovl.tar.gz` viaja dentro de cada release do Chase. Não procures uma release do ChaseOS: não existe, e este README não inventa nenhuma.

| O que queres | Onde está | Como |
|---|---|---|
| **Camada USB mini sistema operacional** (`chaseusb.apkovl.tar.gz`) | [Release mais recente do Chase](https://github.com/iglm/chase/releases/tag/v0.54) | Baixa-a dessa release, verifica o seu SHA-256 publicado e segue o [guia USB](docs/guia-usb.md) |
| **USB portátil** (corre dentro de Windows/Linux/macOS já ligado) | Release do Chase + [guia USB portátil](https://github.com/iglm/chase/blob/main/docs/usb-portable.md) | Duplo clique no lançador; config e cérebro ficam no USB |
| **Preparar o USB arrancável passo a passo** | [docs/guia-usb.md](docs/guia-usb.md) | Alpine standard x86_64 + overlay na raiz + persistência `CHASEDATA` |
| **Provar ao vivo ou instalar junto ao Windows** | [docs/live-e-instalador.md](docs/live-e-instalador.md) | `chase-install` detecta e mostra o plano; nunca encolhe o Windows por sua conta |
| **Todos os instaladores e repos num só lugar** | [chase.lucasmateo.cloud](https://chase.lucasmateo.cloud) | Vitrine pública (fonte em [`site/`](site/)) |
| **Construir a camada tu mesmo** | [`scripts/build-overlay.sh`](scripts/build-overlay.sh) | Ver «Construir a camada» abaixo |

### Arranque em 6 passos (resumo; detalhe no [guia USB](docs/guia-usb.md))

1. USB de 2 GB ou mais (8 GB se guardares documentos). **Prepará-lo apaga o seu conteúdo**: backup primeiro.
2. Baixa a imagem **standard x86_64** do Alpine Linux do seu site oficial e verifica o checksum.
3. Cria o meio arrancável do Alpine numa partição FAT32 (`setup-bootable` é a rota oficial).
4. Copia `chaseusb.apkovl.tar.gz` da [release do Chase](https://github.com/iglm/chase/releases/tag/v0.54) para a raiz da partição de arranque. O nome importa: o hostname é `chaseusb`.
5. Cria a persistência: segunda partição etiquetada exatamente `CHASEDATA` (recomendado) ou pasta `ChaseUSB/` na partição de arranque.
6. Arranca a partir do USB (menu UEFI/BIOS). Da primeira vez, o Chase abre `setup` no console e guarda a configuração no USB. Não coles chaves em chats nem repos.

## 📊 ChaseOS v0.54 e Chase v0.54: versões, ISOs e instaladores reais

Data verified against the real releases on 2026-12-23: [ChaseOS v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) (2026-12-22) is the bootable ISO with Chase v0.54 preloaded on Alpine Linux 3.25.1; [Chase v0.54](https://github.com/iglm/chase/releases/tag/v0.54) (2026-12-22) is the newest standalone agent. They are different versions and are not mixed.

### Current versions compared

| Piece | Version and date | What it is | Where |
|---|---|---|---|
| **ChaseOS** | v0.54 · 2026-12-23 | Bootable Alpine diskless operating system with Chase v0.54 preloaded | [release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) |
| **Chase** | v0.54 · 2026-12-23 | The lightweight personal agent (single Go binary) for your everyday system | [release v0.54](https://github.com/iglm/chase/releases/tag/v0.54) |

### ChaseOS v0.54 ISOs (real sizes)

| Edition | Arquivo (download direto) | Tamanho real |
|---|---|---|
| Lightweight desktop (recommended) | [chaseos-0.54-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-x86_64.iso) | 744 488 960 B |
| SHA-256 of the desktop ISO | [chaseos-0.54-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-x86_64.iso.sha256) | 90 B |
| Terminal only (old PCs or little RAM) | [chaseos-0.54-terminal-x86_64.iso](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-terminal-x86_64.iso) | 638 582 784 B |
| SHA-256 of the terminal ISO | [chaseos-0.54-terminal-x86_64.iso.sha256](https://github.com/iglm/chase-os/releases/download/v0.54/chaseos-0.54-terminal-x86_64.iso.sha256) | 99 B |
| Machine-readable release manifest | [latest.json](https://github.com/iglm/chase-os/releases/download/v0.54/latest.json) | 1 698 B |

#### ⬇️ Qual arquivo baixar? VirtualBox só com Other Linux (64-bit)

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

### O que você quer? Onde está? Como se usa?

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

## Como funciona

| Camada | O que faz |
|---|---|
| **Alpine Linux diskless** | Sistema mínimo que corre em RAM a partir do USB; o disco interno não se toca |
| **Overlay `chaseusb.apkovl.tar.gz`** | Põe o Chase em `/usr/local/bin/chase` e abre-o em tty1; tty2/tty3 ficam de resgate |
| **Rede com fio DHCP (`eth0`)** | Conectividade ao arrancar pela rota confiável |
| **Persistência `CHASEDATA` / `ChaseUSB/`** | Fora da RAM: aí vivem `config/chase.env`, `cerebro/` e o modo de arranque |
| **Telegram seguro por defeito** | Em modo `chat` fica `standby` para não roubar mensagens a outra instância; só o modo `telegram` explícito é o único ouvinte ativo do bot |

---

## Modos de arranque

![Modos do ChaseOS: chat, telegram, desktop, scheduler e shell](docs/assets/modos.svg)

O arquivo `chase-usb-mode.txt` na persistência decide o modo. Se não existe, cria-se com `chat`. Para mudá-lo, edita-o a partir de outro computador ou do console de resgate e reinicia.

| Modo | Resultado | Telegram |
|---|---|---|
| `chat` (defeito) | Console principal com Chase em tty1 | `standby`: não rouba mensagens |
| `telegram` | Chase escuta o bot como instância ativa única | Ativo: usa-o só se nenhum servidor/PC escuta o mesmo bot |
| `desktop` | Interface local de `chase desktop` | Segundo configuração; o chat é a rota confiável sem navegador |
| `scheduler` | Só programador seguro de tarefas | Sem escuta de chat |
| `shell` | Console de resgate para manutenção | Desligado |

Detalhe completo: [docs/arquitectura.md](docs/arquitectura.md).

---

## Alpine hoje vs. Rust amanhã

![Ecossistema Chase: ChaseOS, Chase, GemBridge opcional e vitrine](docs/assets/ecosistema.svg)

| | **ChaseOS sobre Alpine (hoje)** | **ChaseOS nativo em Rust (amanhã)** |
|---|---|---|
| Estado honesto | Produto vigente: Alpine diskless em USB + Chase em console/desktop | Etapa 2 verificada em QEMU/OVMF: sistema de mero terminal, prompt `chase>` com comandos reais, mapa de memória real |
| Base | Alpine Linux mínimo em RAM + overlay apkovl | Núcleo próprio desde zero em [`kernel-rust/`](kernel-rust/), zero crates externos |
| Agente | Chase (Go) a correr de verdade | Ainda não corre o agente |
| Persistência | `CHASEDATA` / `ChaseUSB/` | Quando existam disco e espaço de utilizador verificados |
| Live e instalador | Live desde USB + `chase-install` com planos e freios | Mesmo contrato de experiência; não se promete antes de provar |
| Para quem | Usá-lo hoje em PCs x86_64, reviver equipamentos velhos | Construir, etapa por etapa, a base própria sem sistema operacional por baixo |

A rota Alpine é o produto que funciona hoje e fica intacta; a via Rust nasce em paralelo sem a travar. Detalhe: [docs/kernel-rust.md](docs/kernel-rust.md) e [docs/vision.md](docs/vision.md).

---

## Live e instalador guiado

Como ao instalar Linux: provar ao vivo desde o USB sem tocar no disco e, daí, instalar **ao ladinho do Windows** (arranque dual) ou **tomando todo o disco**. `chase-install` detecta, mostra o plano e **nunca encolhe a partição do Windows por sua conta**: junto ao Windows só instala em espaço livre não atribuído (mínimo 16 GB) e guia a reduzir o volume a partir do próprio Windows se fizer falta. Backup primeiro, sempre. Detalhe: [docs/live-e-instalador.md](docs/live-e-instalador.md).

---

## Construir a camada

Baixa o binário Linux x86_64 de uma [release do Chase](https://github.com/iglm/chase/releases), verifica o seu SHA-256 publicado e:

```sh
sh scripts/build-overlay.sh /ruta/a/chase-linux-amd64 chaseusb.apkovl.tar.gz
sh tests/test-usb-os.sh
```

A prova simula modos, papéis de Telegram, persistência e conteúdo do apkovl sem hardware. Preparar o USB e arrancar: [docs/guia-usb.md](docs/guia-usb.md).

---

## Limites honestos

| Limite | O que significa na prática |
|---|---|
| Só x86_64 (Intel/AMD) hoje | ARM, Raspberry Pi e Apple Silicon estão fora por agora |
| Rede com fio é a rota confiável | Wi-Fi depende do chip e não se promete em qualquer portátil |
| O USB guarda chaves em `config/chase.env` | Trata-o como chave: backup cifrado e rotação se se perder |
| Falta prova em hardware real por equipamento | Há que arrancar um USB concreto e confirmar rede, console e persistência após reiniciar; a camada prova-se sem hardware com [`tests/test-usb-os.sh`](tests/test-usb-os.sh) |
| Sem release própria neste repo | O overlay baixa-se das [releases do Chase](https://github.com/iglm/chase/releases/tag/v0.54) |
| Kernel Rust em etapa 3 | Já saiu de boot services: alocador, ecrã GOP e teclado PS/2 próprios, verificada em QEMU a teclar após a saída; ainda não corre o agente nem promete datas |

---

## Mapa de documentação bilíngue

Toda a documentação existe em espanhol e em inglês, espelho completo.

| Tema | Español | English |
|---|---|---|
| Visão: dois caminhos, duas edições | [docs/vision.md](docs/vision.md) | [docs/vision.en.md](docs/vision.en.md) |
| Arquitetura e fronteira entre irmãozinhos | [docs/arquitectura.md](docs/arquitectura.md) | [docs/architecture.en.md](docs/architecture.en.md) |
| Guia USB passo a passo | [docs/guia-usb.md](docs/guia-usb.md) | [docs/usb-guide.en.md](docs/usb-guide.en.md) |
| Kernel Rust nativo | [docs/kernel-rust.md](docs/kernel-rust.md) | [docs/kernel-rust.en.md](docs/kernel-rust.en.md) |
| Live e instalador guiado | [docs/live-e-instalador.md](docs/live-e-instalador.md) | [docs/live-and-installer.en.md](docs/live-and-installer.en.md) |
| Interconexões do ecossistema | [docs/interconexiones-ecosistema.md](docs/interconexiones-ecosistema.md) | [docs/ecosystem-interconnections.en.md](docs/ecosystem-interconnections.en.md) |
| Filosofia | [docs/filosofia.md](docs/filosofia.md) | [docs/filosofia.en.md](docs/filosofia.en.md) |
| Licenças e monetização | [docs/licencias-monetizacion.md](docs/licencias-monetizacion.md) | [docs/licensing-monetization.en.md](docs/licensing-monetization.en.md) |
| Seis estratégias aplicadas | [docs/seis-estrategias-aplicadas.md](docs/seis-estrategias-aplicadas.md) | [docs/six-strategies-applied.en.md](docs/six-strategies-applied.en.md) |
| Segunda opinião de Gemini aplicada | [docs/segunda-opinion-gemini-aplicada.md](docs/segunda-opinion-gemini-aplicada.md) | [docs/gemini-second-opinion-applied.en.md](docs/gemini-second-opinion-applied.en.md) |
| Chase como fornecedor de modelos locais | [docs/chase-proveedor-modelos-locales.md](docs/chase-proveedor-modelos-locales.md) | [docs/chase-local-model-provider.en.md](docs/chase-local-model-provider.en.md) |
| Mudanças | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.en.md](CHANGELOG.en.md) |
| Vitrine (fonte) | [site/README.md](site/README.md) | [site/README.en.md](site/README.en.md) |

| Comunidade e projeto | Ligação |
|---|---|
| Como contribuir | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Código de conduta | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) |
| Segurança | [SECURITY.md](SECURITY.md) |
| Suporte | [SUPPORT.md](SUPPORT.md) |
| Avisos de terceiros | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) |
| Licença | [LICENSE](LICENSE) |

---

## Doações

Se o ChaseOS te serve, podes apoiar o trabalho de Lucas Mateo Tabares Franco:

- Binance Pay UID: `73300140`
- USDT (BEP20): `0x21a82b85832c9bd69f09481ade36322aff25d125`
- BTC: `16QGQmpUQBnkSLtwcQQk8oYvLP9Er6EJQT`
- TRX (Tron/TRC20, mínimo >0,99 TRX): `TT3zts896npdPcZgv8wTtJRQV7TJzSxaxv`

---

<div align="center">

**ChaseOS** · Autor: **Lucas Mateo Tabares Franco** · Licença [MIT](LICENSE)

[Vitrine](https://chase.lucasmateo.cloud) · [Chase](https://github.com/iglm/chase) · [Releases do Chase](https://github.com/iglm/chase/releases/tag/v0.54)

*O Chase sim usa IA, extremamente eficientemente: ferramentas locais primeiro, modelo só quando faz falta.*

</div>

---

<!-- m374-mapa-visual -->
## 🗺️ Mapa visual do repositório

[![Last commit](https://img.shields.io/github/last-commit/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/commits) [![Repo size](https://img.shields.io/github/repo-size/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![Top language](https://img.shields.io/github/languages/top/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE) [![CI](https://github.com/iglm/chase-os/actions/workflows/ci.yml/badge.svg)](https://github.com/iglm/chase-os/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/iglm/chase-os?style=flat-square)](https://github.com/iglm/chase-os/releases/latest)

Este mapa resume só o que o repositório contém de verdade hoje: 143 arquivos na árvore, linguagem principal Shell e licença MIT. Os selos acima são dinâmicos do GitHub (último commit, tamanho e linguagem), não números escritos à mão; se o repo mudar, o selo muda sozinho.

### Arquitetura e fluxo, num relance

```mermaid
flowchart LR
  U["Pen drive ou ISO gravada"]
  B["Arranque Alpine diskless em RAM"]
  CO["Console ou desktop leve com Chase"]
  P["Persistência em CHASEDATA"]
  K["Kernel Rust experimental (kernel-rust/)"]
  D["Documentação (docs/)"]
  U --> B
  B --> CO
  CO --> P
  P --> CO
  K --> B
  D --> U
```

| O que você quer | Onde está | Como usar / entrar |
|---|---|---|
| Documentação (docs/) | [`docs/`](docs/) | Abra a pasta ou arquivo ligado e siga o seu README ou guia. |
| Kernel Rust experimental (kernel-rust/) | [`kernel-rust/`](kernel-rust/) | Abra a pasta ou arquivo ligado e siga o seu README ou guia. |
| Arranque Alpine diskless em RAM | [`rootfs-desktop/`](rootfs-desktop/) | Abra a pasta ou arquivo ligado e siga o seu README ou guia. |
| Arranque Alpine diskless em RAM | [`rootfs/`](rootfs/) | Abra a pasta ou arquivo ligado e siga o seu README ou guia. |
| Scripts da casa (scripts/) | [`scripts/`](scripts/) | Abra a pasta ou arquivo ligado e siga o seu README ou guia. |
| Perfil do autor | [`site/`](site/) | Abra a pasta ou arquivo ligado e siga o seu README ou guia. |
| Verificação e evidência | [`tests/`](tests/) | Abra a pasta ou arquivo ligado e siga o seu README ou guia. |
| Modelos e ferramentas | [`tools/`](tools/) | Abra a pasta ou arquivo ligado e siga o seu README ou guia. |

### Formas, plataformas e versões reais

| Forma / plataforma | Onde está | Nota honesta |
|---|---|---|
| ISO escritorio liviano v0.54 | [Release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) | Download e notas na página de releases ligada. |
| ISO solo terminal v0.54 | [Release v0.54](https://github.com/iglm/chase-os/releases/tag/v0.54) | Download e notas na página de releases ligada. |
| Capa USB (chaseusb.apkovl) | [rootfs/](rootfs/) | Detalhe passo a passo nas seções acima deste README. |
| Kernel Rust experimental | [kernel-rust/](kernel-rust/) | Detalhe passo a passo nas seções acima deste README. |
| v0.54 · v0.52 · v0.49 · v0.39 | [Releases](https://github.com/iglm/chase-os/releases) | Download e notas na página de releases ligada. |

Autor: **Lucas Mateo Tabares Franco** · Licença MIT · Repositório: [`iglm/chase-os`](https://github.com/iglm/chase-os)
