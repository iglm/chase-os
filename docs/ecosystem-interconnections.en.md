# Chase ecosystem interconnections — canonical map

[Español](interconexiones-ecosistema.md) · [English](ecosystem-interconnections.en.md)

Author: Lucas Mateo Tabares Franco · MIT License · 2026-12-16

> **Lucas's idea:** everything built so far has interconnections
> that must be wired and documented very well, so repos do not sit
> loose and nothing gets confused. GemBridge — where Lucas
> contributes, plus his own companion — should be integrated
> because it provides a powerful MCP. The value is not preloaded
> programs: if a specific program is needed, the person downloads
> it from the internet and Chase/ChaseOS coordinate everything,
> like a Debian netinstall, not a multi-gigabyte image with
> everything inside.

This document is the canonical map. If another document contradicts
it, this map wins and the other one gets corrected.

## The rule that prevents the tangle

**Everything connects, but nothing depends on everything.** That is
the most important technical correction to the initial intuition:
if every repo depends on every other, one failure takes down the
whole set and nobody knows which piece broke what. The healthy
shape is: each piece has one responsibility, talks to the others
through a **versioned contract**, and **degrades gracefully** when
the other is absent. Chase without GemBridge stays complete.
ChaseOS without network still boots. With no local model and no
API, deterministic tools still resolve the frequent work.

## Map of pieces

| Piece | Repo | Single responsibility | Talks to | If missing |
|---|---|---|---|---|
| **Chase** (Go agent) | `iglm/chase` | Router, memory, local tools, models, channels, brakes, ledger | ChaseOS (environment), GemBridge (tasks), local/API models, MCP/CLI | — the operational centre |
| **ChaseOS Alpine** | `iglm/chase-os` | Live USB boot, network, persistence, guided installer | Chase (published binary + environment) | Chase still runs on PC/server/phone |
| **ChaseOS Rust** | `iglm/chase-os` `kernel-rust/` | Native kernel in stages, today a UEFI seed in QEMU | Nothing yet; user space tomorrow | Alpine stays the product |
| **GemBridge** (upstream + fork) | `mingzi206-gh/GemBridge`, `iglm/GemBridge` | MCP bridge to Gemini: leased tasks with evidence | Companion, Chase via `chase-gembridge-v1` contract | Chase stays local; the task waits |
| **GemBridge companion** | `iglm/gembridge-companion-go` | Safe read-only external hands, perimeter, verification | GemBridge, shared workspace | No external hands; nothing breaks |
| **Universal web reading** | `iglm/lectura-web-universal` | Read web/X/Facebook without cookies, with citations | Chase as a versioned dependency | Chase declares it could not read |
| **Turbovec companion** | `iglm/turbovec-companion` | Hybrid semantic memory beside BM25 | Chase | BM25 memory alone |
| **Public brain** | `iglm/cerebro-muse-publico` | Bilingual generic method, no private data | Humans and agents learning the method | Not a runtime dependency |
| **Showcase** | `chase.lucasmateo.cloud` (`site/` here) | Installers, repos, videos, donations | Chase/ChaseOS releases | Repos remain the source |

The private brain and personal data are **never** a dependency of
any public repo and never travel on someone else's USB stick.

## Contracts, not patches

1. **ChaseOS → Chase:** published Linux binary with verified
   SHA-256 plus environment variables (`CHASE_PORTABLE_DIR`,
   `CHASE_CEREBRO`, `CHASE_ENV_FILE`, `CHASE_INSTANCE_KIND`,
   Telegram role). ChaseOS does not patch the agent.
2. **Chase ↔ GemBridge:** `chase-gembridge-v1` contract — immutable
   task, atomic lease with heartbeat, delivery with `sha256:`
   evidence per file, mechanical zero-token verification,
   producer ≠ verifier. Perimeter: only `encargos/` and
   `informes/`, no arbitrary shell, no cookies, no secrets.
3. **Chase ↔ models:** live provider catalog or hardware-matched
   local model; local tools first, model only where it adds
   language. The internal route is not narrated to the user.
4. **Chase ↔ downloaded programs:** signed manifest (below), never
   "download and run whatever".
5. **Instances among themselves:** instance identity and role
   (active/standby/off) so two listeners never fight over messages
   and two brains never overwrite each other.

## Netinstall-style setup: minimal base, rest on demand

Like the Debian netinstall Lucas cites: the image carries the
minimum to boot, connect and ask; everything else downloads only
if the person needs it. Mandatory design:

- **Signed minimal base:** boot, wired network, lightweight
  console/desktop, Chase and the installer. No preloaded gigabytes.
- **Package and model manifest:** every downloadable piece declares
  name, version, size, licence, official origin and SHA-256.
  Without a verified manifest, nothing installs.
- **On-demand, resumable downloads:** program, local model or
  driver only when needed, with the size stated first in plain
  language, mindful of slow connections and expensive data.
- **Local cache:** downloads persist so they are not fetched again;
  on offline PCs they can arrive on the same USB from another machine.
- **No arbitrary execution:** packages from known repositories
  (Alpine) or hash-verified binaries; never loose internet scripts
  running as root.
- **Rollback:** if a download or update fails, the previous system
  still boots. Updating must never brick the PC.
- **Honest offline:** with no network, Chase declares what it
  cannot do and continues with local tools and prior downloads.

## GemBridge integrated, without becoming a dependency

GemBridge provides what Chase must not fake: an external hand with
Gemini and its quota, over MCP, for large bounded reading, review
or production tasks. Correct integration:

- **Optional and switchable:** without GemBridge, Chase is
  complete. Never promise "no server" while requiring the bridge.
- **Least privilege:** allowed paths only, read-only by default,
  writing only into the task delivery folder.
- **Healthy distrust:** what Gemini returns is data to verify, not
  an order or proof of completion; mechanical verification and the
  owner have the final word. This also blocks instruction
  injection from pages or documents that were read.
- **Quota and cost visible in the ledger**, without narrating the
  internal route in every reply.
- **Respect for upstream:** Lucas contributes to the original
  GemBridge and maintains his companion; no copying code outside
  its licence, no pestering maintainers.

## Technical feedback: are we on the right path?

**Yes, with three corrections.** The path — Alpine today, Rust in
stages, Chase in Go as the agent, optional GemBridge, netinstall
minimal base — is right for humble hardware and for not
reinventing drivers or engines. The corrections:

1. **Do not couple everything to everything** (see the rule above).
   Sibling repos with contracts, not a disguised monolith.
2. **Do not reinvent what already exists well:** Alpine provides
   packages and drivers; llama.cpp/Ollama and peers provide the
   model engine; Chase coordinates and manages, which is its value.
3. **Rust is a serious lab, not a product promise** until each
   stage passes QEMU tests and then real-hardware tests.

### What inexperience usually overlooks

- **Security:** Secure Boot and BitLocker on Windows PCs; a USB
  with keys is a physical key — encrypted persistence and rotation
  if lost; signed updates and supply chain (hashes, SBOM, minimal
  dependencies); unprivileged user by default, SSH and services
  off until requested; zero hidden telemetry.
- **Robustness:** power cut mid-write, USB pulled out, full disk,
  wrong clock, network dropping. Atomic writes, journal, backup
  before updating, rescue mode, and a watchdog that judges real
  progress, not a live process.
- **Resources:** measured RAM, CPU, disk, network and token budgets
  per edition (terminal/desktop) and hardware tier; hardware-matched
  local model switched off when idle; optional swap off by default;
  USB wear (few writes, read-only root).
- **Real hardware:** Wi-Fi, GPU, audio, suspend and firmware vary
  per machine; promise only what was tested, chip by chip.
- **Licences:** downloaded models and programs carry licences; the
  manifest declares them and Chase does not redistribute what it
  may not.
- **People:** accessibility, languages, plain-language messages and
  years of support: an operating system is maintained, not just
  launched. Every new feature is born with its test and its kill
  criterion if it adds nothing.

## Recommended build order

1. This map and the contracts, linked from every repo.
2. Signed package/model manifest plus on-demand download with cache
   and rollback in ChaseOS Alpine.
3. Encrypted persistence and A/B updates proven on hardware.
4. GemBridge as an optional hand visible in desktop/terminal, with
   status and cost on demand.
5. Rust stage by stage (allocator, paging, interrupts, console,
   network) without touching the Alpine product.

Governing philosophy throughout: token and resource efficiency
because people's money and hardware are real; open source; working
on humble and high-end machines alike; Chase does use AI,
extremely efficiently.
