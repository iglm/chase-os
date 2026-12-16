# Chase as a local-model provider and manager

[Español](chase-proveedor-modelos-locales.md) · [English](chase-local-model-provider.en.md)

Author: Lucas Mateo Tabares Franco · MIT License · 2026-12-16

> **Lucas's idea:** Chase can become a new provider and manager of
> local models. Its value would not be yet another engine, but the
> system that puts local tools first: using Chase instead of only
> Ollama, a person would have a truly local model without the
> friction of setups that demand large GPUs and large RAM/CPU.

## Verdict: viable, with one non-negotiable nuance

**Yes, it is viable, and it is not rambling.** Two layers must stay
separate:

1. **The inference engine** runs the model weights: llama.cpp,
   Ollama, LM Studio, Jan, LocalAI, vLLM. Most rely on llama.cpp for
   GGUF. Writing a new engine from scratch adds nothing: it would
   reinvent years of CPU/GPU optimization, and Chase cannot make a
   3B model weigh like a 0.5B. The RAM a model needs is set by the
   model and its quantization, not by the manager.
2. **The provider/manager** decides which model fits this machine,
   downloads it from the library (Hugging Face), starts it, stops
   it, swaps it, exposes it to other applications and — this is
   Chase's part — avoids calling it when an exact local tool already
   solved the task. **That layer is Chase territory.**

The honest public sentence: Chase does no magic with model RAM; it
makes a small model perform as if it were bigger, because exact
heavy work (calculation, data, documents, memory, planning) is done
by local tools and only language reaches the model, with context
already trimmed to the relevant lines. This is already proven in
Chase: the 2026-12-15 Spanish battery ran Qwen2.5 0.5B/1.5B/3B with
no GPU, and frequent work resolves with no model at all.

## What Chase adds over using only Ollama

| Today's friction | Chase's answer |
|---|---|
| "Which model do I download for my old PC?" | Detects RAM/disk and recommends only models tested in Spanish for that hardware (`chase modelo-local`, already exists) |
| Downloading, ports and variables | One simple question: download local, paste an API key, or not now; automatic configuration |
| The model stays resident eating RAM | On-demand start, idle shutdown; one resident model at a time |
| Every app sends huge contexts to the model | Local tools first, relevant-line extraction and a hard budget before calling the model |
| No API means no AI; API means spending | Local first, API only as an optional fallback the person chooses |
| Other programs cannot use "my Chase" | Local OpenAI-compatible endpoint so other apps can consume the managed service |

Ollama (MIT), llama.cpp (MIT), Jan (Apache-2.0), GPT4All (MIT) and
LocalAI (MIT) are open engines/servers reusable under their
licenses; LM Studio is a proprietary application. Chase does not
compete with them on inference: it manages them, detects them if
already running and, if none runs, downloads the tested model from
Hugging Face and uses the lightest route. Hugging Face is the
library, not the engine.

## Proposed design (staged, each stage tested)

### Stage 1 — Local manager inside Chase (next step)

- `chase modelos` in plain language: which model exists, its size,
  whether it is running and its RAM use; download, swap and delete
  with confirmation for destructive actions.
- Lifecycle: Chase starts the chosen engine (llama-server bundled
  in ChaseOS/USB; Ollama/LM Studio/Jan if present), waits for
  health, shuts it down when idle and frees RAM.
- Curated, honest catalog: only models tested in Spanish per RAM
  tier (2/4/8 GB), with license, exact size and verified download
  from Hugging Face. No infinite untested catalog.
- On ChaseOS: the engine ships in the USB image so an old PC is
  plug in, choose "1" and talk, installing nothing else.

### Stage 2 — Chase as provider for other applications

- `chase servir-modelos`: local `127.0.0.1` OpenAI-compatible
  endpoint (`/v1/models`, `/v1/chat/completions`), off by default,
  never exposed to the network without an explicit decision and key.
- Two declared modes: **raw** (passes through to the local model,
  full compatibility) and **Chase** (local tools first, trimmed
  context and budget; the answer arrives solved with a small model).
  The mode is chosen by model name, with no surprises.
- Local usage ledger: what resolved without a model, what called
  the local model and what, if anything, went to an API. Not
  narrated in every reply; visible on demand.

### Stage 3 — Only with real adoption

- Catalog expanded by language/task under the same testing rule,
  local embedding/voice models managed the same way, and
  preconfigured USB packages for humble machines.

## New repo or module?

**Today: a module inside Chase, not a new repo.** Reasons:

- The value is coordination with the agent (tools, memory, budget,
  guardrails). Splitting now would duplicate configuration,
  installers and releases, creating friction between siblings —
  exactly what Lucas asked to avoid.
- ChaseOS is already the boot sibling; the manager lives in the
  agent (`internal/localmodel`) and ChaseOS only bundles the engine
  in the image and offers the choice at first boot.
- Criteria for a sibling repo (`chase-models` or similar) to be
  born: external applications consuming the endpoint stably, the
  catalog/manager needing its own release cadence, or someone
  wanting the manager without the agent. Then it is extracted with
  a proven contract, not before.

## Honest limits

- A small local model does not match a large cloud model in open
  judgment; Chase compensates with exact tools, it does not hide it.
- Without a GPU, CPU sets the speed: short answers and small
  context are design, not defects.
- Under 2 GB RAM: no honest local model; deterministic mode or an
  optional API.
- Serving third parties over the network turns the PC into a
  server: out of scope by default; local and private first.

Chase does use AI, extremely efficiently. As a local provider, the
promise is Lucas's same philosophy: a person with no money for
expensive APIs and no large GPU gets useful AI on their own machine,
on humble hardware and on high-end hardware alike.
