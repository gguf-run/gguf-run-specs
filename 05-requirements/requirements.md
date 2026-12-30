# Requirements — gguf-run

## Scope

Functional requirements (FR) and non-functional requirements (NFR) for
gguf-run. Each requirement carries an RFC 2119 level and a Verification line
naming the probe that proves it. Status notes mark known gaps; gaps link
milestones in `11-implementation-plan/`.

## Functional Requirements

- **FR-001**: The `run` command MUST resolve a model reference in this order:
  URL, `.cgp` file, `.cgp` directory, local GGUF file, Hugging Face search.
  Verification: probe each reference kind on a test machine; evidence
  `main.go:409` resolveModel.
- **FR-002**: With no prompt, the system MUST run an interactive loop that
  generates per submitted line and exits on `/exit`, `/quit`, EOF, or Ctrl+C.
  Verification: scripted stdin session produces streamed output.
- **FR-003**: With `-p`, the system MUST generate one completion to stdout
  and exit. Verification: `gguf-run run -p "..." <model>` exits 0 with text.
- **FR-004**: `server` MUST listen on the configured address and MUST serve
  `GET /health` plus `POST /v1/completions` and `POST /v1/chat/completions`
  returning completions from the loaded model.
  Verification: curl both endpoints against a small model.
  Status: **gap** — completions return HTTP 501 today
  (`ggufrun/run.go:160`); milestone M3.
- **FR-005**: `list` MUST show cached model name, size, and modified time;
  `rm` MUST remove by exact name, extensionless name, or partial match.
  Verification: seed cache, list, remove, re-list.
- **FR-006**: `pull` MUST download and cache a model without launching inference.
  Verification: pull a small model; cache file passes GGUF magic check.
- **FR-007**: `package` MUST emit a `.cgp` tar.gz whose `cognitive.json`
  conforms to SCHEMA-CGP-1 (`06-schemas/`). Verification: unpack output and
  validate fields; evidence `ggufrun/cgp.go:108`.
- **FR-008**: The Go library MUST expose search (`ggufrun.Search`,
  `SearchBest`), download (`Download`, `SearchAndDownload`), cache
  (`ListCached`, `RemoveCached`), packaging (`BuildCgp`, `ReadGgufRef`), and
  inference (`llama.LoadModel`, `Context.Generate`) without subprocesses.
  Verification: `go vet ./...` and `go build ./...` green in CI.
- **FR-009**: A cache file with valid GGUF magic MUST be reused without
  re-download; a corrupt cache file MUST be replaced. Verification: poisoned
  cache probe; evidence `ggufrun/download.go:17`, `:33`.
- **FR-010**: The legacy flag form (`-q <query>`, `-m <path>`) MUST keep
  working. Verification: legacy invocation generates output.
- **FR-011**: Arguments after `--` MUST be forwarded to the inference engine
  where mappable to generation options, or MUST produce an explicit error.
  Verification: probe with a tuning flag. Status: **gap** — extra args are
  currently ignored in library mode; milestone M5.
- **FR-012**: Library loading MUST follow ADR-004 fallback order and MUST
  refuse auto-download on musl with guidance. Verification: Alpine probe
  shows the refusal message; evidence
  `ggufrun/llama/loader_download.go:35`.
- **FR-013**: Backend plugins MUST load before model load, via
  `GGML_BACKEND_PATH`, a path-scoped load, or a direct CPU backend load, and
  registry/device counts MUST be observable on stderr. Verification: run log
  shows `reg_count >= 1` before load; evidence `ggufrun/run.go:233`.
- **FR-014**: Sampling MUST apply temperature and repetition penalty, and
  MUST apply top-k, top-p, min-p, typical-p, frequency penalty, presence
  penalty, and seed when options set them. Verification: seeded/differential
  sampling probe. Status: **partial** — only temperature, repetition
  penalty, and argmax apply today (`ggufrun/llama/model.go:344`); milestone M4.
- **FR-015**: Generation MUST stream tokens through the callback as they are
  produced when streaming is requested. Verification: callback counter equals
  emitted pieces in a probe.
- **FR-016**: Generation MUST stop at EOS (unless ignored), at a configured
  stop sequence, or at the token budget. Verification: tiny-budget probe
  terminates at budget.
- **FR-017**: Tokenize/token-to-piece/special-token calls MUST use the vocab
  handle when available (ADR-003). Verification: tokenize probe on current
  llama.cpp returns sane ids; evidence `ggufrun/llama/model.go:95`.
- **FR-018**: Every decode batch MUST carry per-token `n_seq_id` arrays.
  Verification: multi-token prefill probe completes with rc=0 (regression
  probe for the closed decode crash).

## Non-Functional Requirements

- **NFR-001 (performance)**: Release builds MUST use `CGO_ENABLED=0`;
  FFI overhead MUST stay negligible relative to inference time.
  Verification: CI build env + timing note per release probe.
- **NFR-002 (portability)**: Releases MUST cover Linux, macOS, and Windows
  on amd64/arm64 where llama.cpp artifacts exist. Verification: release
  artifact list per tag.
- **NFR-003 (reliability)**: Param structs MUST come from library defaults
  (ADR-002); symbol registration MUST tolerate renamed APIs via fallback
  names. Verification: run against two llama.cpp generations (b9564-era and
  current) without crash.
- **NFR-004 (security, SECv1)**: No secret value SHALL appear in source, CI
  logs, specs, or chat output. Credentials MUST pass to CLIs via stdin only;
  session exports MUST stay gitignored. Verification: SECv1 integrity checks
  in `09-housekeeping/`; `git ls-files` shows no `.sessions`, `.env`, or
  credential path.
- **NFR-005 (operability)**: Diagnostics MUST go to stderr; generated text
  MUST go to stdout. Verification: redirect streams in a probe and diff.
- **NFR-006 (compliance)**: Downloads MUST use HTTPS; checksum fields in
  `.cgp` manifests SHOULD be verified when present. Verification: manifest
  probe with mismatched checksum is rejected (target; milestone M6).
- **NFR-007 (dependencies)**: Runtime dependencies MUST stay minimal and
  pinned in `go.mod` (purego, golang.org/x/sys, finder). Verification:
  `go.mod` review per release; CI `go mod download` from lockfile sums.

## Normative Statements (RFC 2119)

- Every FR and NFR above MUST carry a unique identifier and a Verification line.
- A requirement marked as a gap MUST link its milestone in
  `11-implementation-plan/` and MUST NOT be reported as delivered.
- Changing a MUST to a SHOULD (or the reverse) MUST happen through an ADR
  in `04-adrs/`.

## Open Questions

- Does FR-004 require OpenAI streaming (`stream: true` SSE) at first delivery?
- FR-011: forward unmappable llama.cpp flags, or reject them with an error list?

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial FR-001..FR-018, NFR-001..NFR-007 | Initial authoring; gaps verified against code |
