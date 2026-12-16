# Six strategies applied — Chase and ChaseOS

[Español](seis-estrategias-aplicadas.md) · [English](six-strategies-applied.en.md)

Author: Lucas Mateo Tabares Franco · MIT License · 2026-12-16

Unit of progress from today: **end-to-end verified capability**, not
release or repository count. Every claim is labeled
`PROBADO_PRODUCCION`, `PROBADO_SIMULACION`, `HIPOTESIS`,
`DECISION_LUCAS` or `REVISION_LEGAL`.

## 1. Human and environment friction budget

Beyond tokens and RAM, each key flow measures time to first useful
result, success rate without manual intervention, and technical
decisions asked of the user (goal: zero on the normal path). Flows:
install, first chat, offline query, local model, error recovery.
Local-model failure degrades cleanly to a deterministic answer or a
short clarification. Every error states, in plain language, what
happened, the risk, and the single safe next step.

## 2. Validation rings, not release chains

Internal experimental channel for fast builds; stable releases only
with a short exit checklist: clean run, deterministic flow intact,
verified SHA-256 and manifest, real-environment or VM test as
applicable, bilingual notes and improvement report. Small changes
are grouped by functional goal. Lucas's rule stands: every Chase
change requires installers; the adjustment is fewer fronts per
release, not releases without installers.

## 3. Three lanes with hard boundaries

- **Chase core (Go):** stability, zero-token determinism for frequent
  work, security, clear docs. Top priority.
- **Portable product (Alpine + USB + local model):** predictable
  boot, safe persistence, zero friction on modest hardware.
- **Laboratory (Rust kernel, real dual-boot, advanced manager):**
  bounded blocks with pause criteria; never blocks the core, never
  narrated as product.

Nothing depends on everything: versioned contracts, graceful
degradation.

## 4. Spanish endurance and fidelity tests

Small, demanding corpus of real multi-step Spanish cases: incomplete
input, ambiguous data, follow-ups, misleading input. Per supported
model: factual accuracy, format adherence, invention rate when data
is missing, sustained latency, real free RAM. Regression tests kept
separate from model evaluation tests.

## 5. Artifact and license traceability

Every downloadable or packaged artifact carries exact origin,
version, SHA-256 and the verified license of the exact artifact, not
the family. Permanent gate in
[licensing-monetization.en.md](licensing-monetization.en.md). Before
charging: what is open MIT, what requires third-party compliance
(Alpine GPL, model licenses, API terms), and what is not included
(24/7 support, guarantees on external models). `REVISION_LEGAL`
before selling USBs, packages or services.

## 6. Graceful degradation

Atomic writes with prior backup for configuration and critical
state; power cuts or removed USBs leave no half-written files. Each
flow declares what needs network, what is 100% local, and what
happens if Hugging Face, OpenRouter or GitHub do not respond: clear
message, local tools intact, no invented results, no blind retries.

## Execution order

1. Real USB/Spanish-model test protocol (strategies 1 and 4) and
   license/distribution matrix (5), in parallel.
2. Validation rings in the release process (2).
3. Atomic writes and per-flow network/local declaration (6).
4. Lanes (3) as the permanent 30/90-day focus rule already in force
   in [gemini-second-opinion-applied.en.md](gemini-second-opinion-applied.en.md).
