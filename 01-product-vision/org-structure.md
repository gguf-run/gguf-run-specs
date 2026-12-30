# Org Structure — gguf-run

## Scope

This file records the sponsoring organization, accountable roles, and
escalation paths for gguf-run specifications and implementation. Decisions
follow Vibe Leading: one Pilot accountable for intent, specialist agents for
execution, scoreboard telemetry (CI, releases) instead of status meetings.

## Sponsoring Organization

- GitHub organization: `gguf-run`
- Products: `gguf-run` (this product) and `finder` (sibling; separate specs repo)
- Ecosystem: CognitiveOS packages (`.cgp`) distributed through the CognitiveOS
  package manager

## Roles

| Role | Duty | Accountable for |
|---|---|---|
| Pilot | Sets intent (Vibe / Mission Script), owns releases and normative conflicts | All folders in this repo; release tags |
| Ops Mechanic (agent-assisted) | Maintains CI, build, Docker publish, dependency updates | `07-sdlc/`, `08-code-conventions/`, `10-script-helpers/` |
| Logic Navigator (agent-assisted) | Maps goals into requirements, schemas, traceability | `02-prd/`, `05-requirements/`, `06-schemas/`, `11-implementation-plan/` |
| Creative Pilot (agent-assisted) | Crafts Mission Scripts and user-facing documentation | `01-product-vision/`, tutorials |
| Risk Spotter (agent-assisted) | Watches hallucination debt, secret hygiene (SECv1), privacy | `09-housekeeping/`, NFR security items |

The first release line operates with a single human Pilot supported by
specialist agents. Role separation documents accountability even when one
human holds several seats.

## Escalation Paths

- Normative conflict (two MUST statements in tension, or MUST versus SHOULD):
  the Pilot decides; the decision MUST be recorded as an ADR in `04-adrs/`.
- Security exposure (SECv1 `SEC-INC`): work stops, the Risk Spotter records
  the incident without repeating any secret value, and affected credentials
  rotate before further use.
- Release blockers: CI red on `development` blocks promotion to `main`.

## Normative Statements (RFC 2119)

- The Pilot MUST be the single accountable owner for every folder in this repo.
- Specialist agents MUST NOT merge their own normative changes without the
  CI gates defined in `07-sdlc/` passing.
- An ADR MUST record every resolution of a normative conflict.
- Session histories and credential stores MUST NOT enter any gguf-run
  repository (SECv1 zero-exposure rule).

## Open Questions

- Which named humans, beyond the Pilot, hold review rights per folder? (See
  approval gates in `07-sdlc/`.)

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial statements | Initial authoring |
