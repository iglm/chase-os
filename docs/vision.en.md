# ChaseOS vision — a new generation of agentic operating systems

[Español](vision.md) · [English](vision.en.md)

Author: Lucas Mateo Tabares Franco · MIT License · 2026-12-16

> **This is vision, not status:** what follows is Lucas's idea and
> where the project is heading. Today's measured status —ISO with
> Chase v0.48.0 preloaded (published ISO current and matching
> manifiesto.env 2026-12-18) tested in QEMU, Secure Boot for live boot
> only with no `-secureboot` asset in the release, real hardware
> per model pending and the Rust kernel at
> laboratory stage 3— is in [iso-booteable.en.md](iso-booteable.en.md)
> and [kernel-rust.en.md](kernel-rust.en.md).


> **Lucas's idea:** ChaseOS on Alpine and native ChaseOS in Rust will
> be two paths of the same product. Each will have a lightweight
> terminal-only edition and an edition with the `chase desktop`
> interface. If the coordination tools are implemented well, an old
> PC will boot from USB and wake up as a useful agentic machine.
> That is the birth of a new generation of agentic operating systems.

## What "agentic operating system" means

A traditional operating system boots and waits for orders program by
program. An agentic operating system boots with a resident agent
that knows its memory, tools, limits and pending work, and
coordinates the pieces for the user in natural language. The agent
does not replace the system: it inhabits it. Boot, hardware,
networking and persistence stay below; above, Chase decides which
local tool solves the task, when a model is needed and when to ask
for authorization.

The non-negotiable precision: **Chase does use AI, extremely
efficiently.** Frequent work is solved with exact local tools; the
model enters only where language or judgment adds value.

## Two paths, without friction between them

| Path | Honest status | Purpose |
|---|---|---|
| **ChaseOS on Alpine** (`iglm/chase-os`) | Current product: diskless Alpine on USB + Chase on console | Use it today on x86_64 PCs, revive old machines, `CHASEDATA` persistence |
| **Native ChaseOS in Rust** (`kernel-rust/`) | Stage 3 verified in QEMU: exited boot services, own allocator, GOP and PS/2; a laboratory | Build, stage by stage, our own base with no OS underneath |
| **Chase, the Go agent** (`iglm/chase`) | Mature product: single binary, terminal and `chase desktop` | The operational intelligence inhabiting both paths without changing its design |

Keeping them separate avoids friction: the agent evolves in its
repo, the Alpine shell in the sibling repo and the Rust kernel as
the native track. The contract between pieces is explicit —
published binary, environment, persistence and instance role — so no
layer patches another or duplicates its logic.

## Two editions on each path

### Lightweight edition — terminal only

- Boots straight into the Chase chat on console, no graphics.
- For old PCs, headless servers, gateways and low-RAM machines:
  the minimum for networking, persistence and the agent.
- Service modes: `chat`, `telegram`, `scheduler` and rescue
  `shell`, with a single active poller per bot.

### Desktop edition — the Chase desktop

- The same agent with the `chase desktop` interface: main chat,
  parallel chats, view-only channels, connectors, graph, notes and
  settings.
- On Alpine, `desktop` mode over the same persistence. On the Rust
  track it arrives once display, input and user space are verified;
  it is not promised before it is proven.
- Terminal and desktop share brain, configuration and ledger: two
  faces of the same Chase, not two products.

## The coordination tools that make it possible

The vision only works if everything coordinates without the user as
glue. The needed pieces, in order:

1. **Instance identity and roles** — each Chase knows whether it is
   USB, server, PC or phone, and whether it polls Telegram as
   active, standby or off. Never two pollers fighting over messages.
2. **Portable persistence** — brain, configuration and mode travel
   on the USB (`CHASEDATA`/`ChaseUSB/`); the internal disk is
   untouched.
3. **Safe updates** — `/update` with verified checksum and an
   improvements report; installers regenerated on every change.
4. **Local tools first** — exact calculation, data, documents,
   memory and planning without spending model calls; the internal
   route is not narrated to the user on every reply.
5. **Operational brakes** — payments, publishing, deletions and
   signatures only with prior authorization; secrets never in repos.
6. **Honest hardware abstraction** — wired networking first, Wi-Fi
   chip by chip with real proof, optional swap off by default and
   sensors as readings into a gateway, not firmware.
7. **Proof per stage** — every step lands with automated tests
   (QEMU for Rust, simulation for Alpine) and, where applicable,
   declared real-hardware proof.

## Old PCs: the first frontier

A computer that no longer serves a heavy system still has a CPU,
network and disk. With a ChaseOS USB it can return as an agentic
terminal, scheduled-task node, sensor gateway or lightweight
desktop, installing nothing on its disk. That is the vision's trial
by fire: real usefulness on humble hardware, measured in RAM and
boot time, not promises.

## The showcase: chase.lucasmateo.cloud

The project is mature enough for its own page:
**https://chase.lucasmateo.cloud** is the public showcase for Chase
and ChaseOS — what it is, installers, repos, operating-system
installers, videos and donations. The page source lives in `site/`
in this repo so it evolves with the product.

## Monetization: later, once the project is solid

Lucas has not sought monetization yet, waiting for a solid, mature
project. When the time comes, the natural routes — without closing
the open MIT core — are: donations (already active), assisted setup
and support, managed agents for professionals and small businesses,
preconfigured ChaseOS USB sticks, and the author's courses and
books. The rule: first make it work and prove it in real hands;
money follows usefulness, not the other way around.

## Honest limits today

- Alpine: x86_64, reliable wired networking, no universal Wi-Fi
  promise, real-hardware proof still per machine.
- Rust: stage-1 seed; it does not run the agent yet and has no real
  drivers. The Go binary will need user space or a ported agent core.
- USB desktop: existing mode on Alpine; its smoothness on old PCs
  is measured machine by machine before claiming it.
