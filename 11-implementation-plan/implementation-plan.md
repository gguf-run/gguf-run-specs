# Implementation Plan — gguf-run

## Scope

Milestones that close the gap between these normative specifications and
the current implementation, with dependencies, sizing, traceability, and
rollback. Sizing is T-shirt relative (S/M/L), not a date commitment.

## Milestones

| ID | Milestone | Size | Depends on | Closes |
|---|---|---|---|---|
| M1 | Automated embedded-library population: bump `LLAMA_CPP_BUILD` and loader pin together past b6099 to a tested current release; teach `populate-libs` the CPU-backend plugin layout (incl. musl/Alpine assets); `verify-libs` gate in CI | L | — | FR-012, NFR-002; ADR-004 gap |
| M2 | Resolve the runtime libffi dependency: bundle libffi per platform or document it as a hard prerequisite in install docs and `--help` | M | M1 | NFR-001, ADR-001 consequence |
| M3 | Implement HTTP completions: `POST /v1/completions`, `POST /v1/chat/completions` (request validation, model check, streaming decision), auth via configured API keys | M | — | FR-004, SCHEMA-API-1 |
| M4 | Full sampling: apply top-k, top-p, min-p, typical-p, frequency/presence penalties, and seed in `Generate` (today: temperature + repetition penalty + argmax only) | M | — | FR-014 |
| M5 | Flag passthrough decision: map `--` extra args to generation options or reject unmappable flags loudly | S | — | FR-011 |
| M6 | SECv1 tooling: `scripts/secrets-sync.sh` dry-run-first sync, `.env.*.template` scaffolds when credentials appear, name-only CI integrity scan | M | — | NFR-004, NFR-006 (partially) |
| M7 | Chat-template support for instruct models in CLI and server paths | M | M3 | US-001 quality; PRD open question |
| M8 | Regression probes in CI: gofmt gate; tokenize/decode/batch-shape probes with a tiny test model; two-generation library run | M | M1 | NFR-003, FR-017, FR-018 |

## Dependency Notes

- M1 gates M2 and strengthens M8; M3 and M4 are independent of M1.
- M6 is REQUIRED before any credential enters the workflow; it is not
  required for the current anonymous-access operation.

## Rollback Strategy

- Development-line rollback: revert the merge commit on `development`
  (merge, never rebase), via a `fix/` topic branch.
- Release rollback: a published tag, Go module version, and Docker image
  are immutable. A defective release MUST be superseded by a new PATCH
  release; tags MUST NOT be moved or deleted after publish.
- Data rollback: `.cgp` schema changes MUST keep SCHEMA-CGP-1 readers
  tolerant of unknown fields so older binaries keep reading newer packages'
  additive fields.

## Traceability Matrix

| Req | Milestone / status |
|---|---|
| FR-001, FR-002, FR-003, FR-005, FR-006, FR-007, FR-008, FR-009, FR-010, FR-012 (partial), FR-013, FR-015, FR-016, FR-017, FR-018 | Delivered (probed during v0.8.x verification) |
| FR-004 | M3 |
| FR-011 | M5 |
| FR-012 (embedded-first completeness) | M1 |
| FR-014 | M4 |
| NFR-001 | M2 (libffi resolution) |
| NFR-002 | M1 |
| NFR-003 | M8 |
| NFR-004 | M6 (tooling); policy effective immediately |
| NFR-005 | Delivered (stream contract in `06-schemas/`) |
| NFR-006 | M6 (checksum verification) |
| NFR-007 | Delivered (pinned `go.mod`; quarterly review in `09-housekeeping/`) |

## Normative Statements (RFC 2119)

- A milestone MUST NOT be reported complete without its Verification probe
  recorded on the merging PR.
- Rollback of a release MUST take the form of a superseding PATCH release.
- New gaps discovered during implementation MUST enter this plan as backlog
  items with severity before the introducing PR merges.

## Open Questions

- Dates: attach release-train dates after M1 sizing.

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial milestones M1..M8 | Backlog derived from code-vs-spec gaps at authoring |
