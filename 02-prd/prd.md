# Product Requirement Document — gguf-run

## Scope

Goals, non-goals, user stories, and acceptance criteria for gguf-run.
Requirement identifiers (FR/NFR) live in `05-requirements/`; every user story
here maps to at least one FR there.

## Goals

- G1: One command from model reference to running inference.
- G2: One downloadable artifact per platform; no separate llama.cpp install.
- G3: First-class `.cgp` packaging for the CognitiveOS ecosystem.
- G4: A documented HTTP serving mode and an importable Go library.

## Non-Goals

- Training, fine-tuning, or converting models into GGUF format.
- Developing GGML kernels or GPU backends.
- Hosting models for third parties.
- A graphical user interface.

## User Stories

| ID | Story | Maps to |
|---|---|---|
| US-001 | As an Edge Operator, I run a model by name and chat with it, so first inference needs one command. | FR-001, FR-002 |
| US-002 | As an operator in a script, I pass a prompt and receive one generated completion, so automation needs no interactive terminal. | FR-003 |
| US-003 | As an API Consumer, I call a local HTTP completions endpoint, so other programs reuse the loaded model. | FR-004 |
| US-004 | As an operator, I list and remove cached models, so disk usage stays under my control. | FR-005 |
| US-005 | As an operator, I download a model without running it, so preparation and execution stay separate. | FR-006 |
| US-006 | As a CognitiveOS Integrator, I package a model reference as a `.cgp`, so distribution rides the CognitiveOS package manager. | FR-007 |
| US-007 | As a Library Consumer, I import search/download/run functions in Go, so embedding needs no subprocess management. | FR-008 |
| US-008 | As an operator with a slow link, I reuse a valid cached model file instead of re-downloading. | FR-009 |
| US-009 | As a long-time user, I keep the legacy `-q`/`-m` flag form working, so existing scripts do not break. | FR-010 |
| US-010 | As an operator, I pass extra llama.cpp flags after `--`, so advanced tuning needs no new gguf-run flags. | FR-011 |

## Acceptance Criteria

- US-001/US-002: the documented command produces generated text on a clean
  supported machine (probe recorded per release).
- US-003: `POST /v1/chat/completions` returns a completion for a loaded model.
  Status: **not yet implemented** — endpoint returns HTTP 501
  (`ggufrun/run.go:160`). Tracked as milestone M3 in `11-implementation-plan/`.
- US-006: `gguf-run package <model>` emits a `.cgp` archive whose
  `cognitive.json` carries a resolvable `weights.remote` reference.
- US-009: a cache hit on a file with GGUF magic bytes skips the download.

## Stakeholder Register

| Stakeholder | Interest | Accountable owner |
|---|---|---|
| Pilot (maintainer) | Releases, normative decisions, spec approval | Pilot |
| Edge Operator | One-command run, cache control | Pilot |
| CognitiveOS Integrator | `.cgp` format stability | Pilot |
| Library Consumer | Go API stability | Pilot |
| API Consumer | HTTP endpoint behaviour | Pilot |
| Risk Spotter (agent) | Secret hygiene, hallucination debt in specs | Pilot |

Every FR/NFR in `05-requirements/` is accountable to the Pilot; specialist
agents contribute drafts, the Pilot approves.

## Normative Statements (RFC 2119)

- Every user story in this document MUST map to at least one FR in
  `05-requirements/`.
- A story whose acceptance probe fails MUST NOT be described as delivered.
- Non-goals MUST NOT acquire requirements without an ADR recording the scope change.

## Open Questions

- Chat-template application for instruct models: which prompts receive a
  template, and where does templating live (CLI, library, server)?

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial statements | Initial authoring; US-003 marked unimplemented from code evidence |
