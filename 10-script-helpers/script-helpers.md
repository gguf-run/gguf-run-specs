# Script Helpers — gguf-run

## Scope

Normative helper entry points: purpose, preconditions, postconditions, and
RFC 2119 flags. Flags use SECv1 conventions where credentials are involved:
sync-style helpers default to `--dry-run` (names and targets only) and
require explicit `--apply` to write.

## Makefile Targets (source repo root)

| Target | Purpose | Preconditions | Postconditions |
|---|---|---|---|
| `populate-libs` (default via `all`) | Download pinned llama.cpp pre-built libraries into `ggufrun/llama/libs/<platform>/` for embedding | Network access; `LLAMA_CPP_BUILD` pin set | Library files present per platform; placeholders replaced |
| `verify-libs` | Report embedded library presence per platform | `populate-libs` attempted | Exit status reflects completeness |
| `build` | Populate libs, then build the binary | Go toolchain | `gguf-run` binary produced |
| `build-all` | Cross-compile for every supported platform | Go toolchain | Per-platform binaries produced |
| `clean` | Remove downloaded libraries and build outputs | — | Tree back to placeholder state |

Normative notes:

- The `LLAMA_CPP_BUILD` pin MUST match the loader's pinned build
  (`ggufrun/llama/loader_download.go`); divergent pins MUST be treated as
  drift and fixed together (milestone M1). Evidence at authoring time: both
  pins read `b6099` while tested runtime libraries are newer — backlog item.
- `populate-libs` SHOULD fail loudly on a missing platform asset instead of
  leaving a placeholder in place.

## secrets-sync (planned, SECv1 pattern)

- Purpose: sync bootstrap/third-party credentials from `.credentials/` into
  the CI secret store, idempotently; internal secrets are generated inside
  CI and MUST NOT transit a workstation.
- Preconditions: `.credentials/<project>/` populated by a human out of band;
  shell tracing off.
- Flags: `--dry-run` (default; lists names/targets only), `--apply` (writes
  via stdin). Extraction MUST use the `export NAME=$(sed|cat ...)` pattern
  with trap-armed `unset` and non-empty preflight asserts.
- Postconditions: store holds the named secrets; no value appears in logs.
- Status: planned (milestone M6); no script exists in the source repo yet,
  and none is REQUIRED for current anonymous-HF operation.

## Probe Helpers (debug, not release path)

- `cmd/testtokenize` (source repo): manual purego/libffi tokenize harness
  kept from crash isolation. It still passes a model handle where current
  libraries expect a vocab handle and MUST be updated before reliance
  (ADR-003), or removed. Probe helpers MUST NOT be linked into release
  binaries.

## Release Helpers

- Tagging uses plain git (`git tag -a vX.Y.Z -m ...`, then push) per
  `07-sdlc/`; no script automation is REQUIRED.
- Docker publish runs from CI on tag push only.

## Normative Statements (RFC 2119)

- `populate-libs` MUST NOT silently succeed with placeholder libraries when
  a platform asset is missing.
- Credential sync helpers MUST default to `--dry-run`.
- Probe helpers MUST NOT enter the release binary path.

## Open Questions

- Should `verify-libs` gate CI once embedded population is automated (M1)?

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial statements | Makefile surface documented; secrets-sync planned per SECv1 |
