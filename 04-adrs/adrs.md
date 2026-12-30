# Architecture Decision Records — gguf-run

## Scope

Durable decisions that bind future work. Each ADR carries Title, Status,
Context, Decision (RFC 2119), Consequences, and Related ADRs.

---

## ADR-001: Direct purego/libffi bindings instead of subprocess or CGO wrappers

- **Status:** Accepted
- **Context:** Spawning `llama-cli` made gguf-run depend on an external install
  and a subprocess lifecycle. CGO wrapper libraries added build complexity
  and a dependency of their own, and struct-by-value calling needed libffi
  semantics that plain function registration cannot express.
- **Decision:** The system MUST call llama.cpp shared libraries directly via
  purego, using libffi (`ffi_prep_cif`/`ffi_call`) for struct-by-value calls.
  Release binaries MUST build with `CGO_ENABLED=0`.
- **Consequences:** Zero CGO toolchain requirement; a runtime libffi
  dependency exists today and MUST be documented or bundled (open question in
  `03-architecture/`). FFI boundary rules in `03-architecture/` become
  load-bearing.
- **Related:** ADR-002, ADR-004

## ADR-002: Library default-params buffers instead of mirrored structs

- **Status:** Accepted
- **Context:** Hand-mirrored `llama_model_params` (72 B, b9564) and
  `llama_context_params` (160 B, b9672) layouts crashed newer libllama
  (80 B / 176 B) inside `llama_model_load_from_file`: layout drift is
  guaranteed upstream.
- **Decision:** Param structs MUST be obtained from
  `llama_model_default_params` / `llama_context_default_params` into
  oversized opaque buffers, passed by value through libffi, and patched only
  at stable offsets (`n_gpu_layers` @16; `n_ctx`/`n_batch`/`n_ubatch` @0/4/8).
- **Consequences:** Layout drift stops being a crash class; new upstream
  fields inherit library defaults. Offset additions require evidence
  (header reading plus a default-params probe), recorded here by amendment.
- **Related:** ADR-001

## ADR-003: Vocab-handle tokenization with model-handle fallback

- **Status:** Accepted
- **Context:** Current llama.cpp tokenize/vocab APIs take `vocab*`;
  older releases take `model*`. Passing the wrong pointer crashes
  deterministically (`vector::_M_range_check`).
- **Decision:** The system MUST cache the handle from
  `llama_model_get_vocab` when the symbol exists and pass it to tokenize,
  token-to-piece, and special-token APIs; otherwise it MUST fall back to the
  model handle.
- **Consequences:** One code path serves old and new libraries. Symbol
  registration MUST try fallback names (`llama_vocab_*` then `llama_token_*`).
- **Related:** ADR-001

## ADR-004: Loader fallback chain — embedded, system, auto-download

- **Status:** Accepted
- **Context:** A single-binary zero-install experience needs libraries
  present at runtime, but pre-built llama.cpp artifacts link glibc and
  refuse to load on musl systems.
- **Decision:** The loader MUST try, in order: embedded libraries extracted
  to the cache, system library paths, then HTTP auto-download. Auto-download
  MUST refuse on musl systems with install guidance instead of a load error.
- **Consequences:** Embedded population is the remaining gap to the
  zero-install vision (placeholder directories today; manual
  `make populate-libs`). Docker images install libraries via apk.
- **Related:** ADR-001; milestone M1 in `11-implementation-plan/`

## ADR-005: GHW workflow adoption

- **Status:** Accepted
- **Context:** Direct-to-`main` pushes produced untagged releases and
  bypassed review; CI and branch gates were absent.
- **Decision:** Work MUST land on topic branches from `development` via PRs
  into `development`; promotion to `main` MUST use a release PR; releases
  MUST use annotated SemVer tags on `main`; rebase MUST NOT be used.
  Compliant PRs (checks green, CLEAN) MAY merge autonomously.
- **Consequences:** `main` and `development` carry branch protection
  (required PR + required CI context). Direct pushes occur only on explicit
  maintainer instruction.
- **Related:** `07-sdlc/`

## ADR-006: SECv1 zero-exposure for sessions and credentials

- **Status:** Accepted
- **Context:** Session histories contain operational detail and MUST be
  treated as sensitive. Secret values in chat, logs, prompts, or durable
  documents create rotation-grade exposure.
- **Decision:** Session exports MUST stay gitignored and MUST NOT be copied
  into specifications; intent MAY be distilled into normative statements
  without verbatim text. Credentials MUST be handled by name only through
  the SECv1 patterns in `09-housekeeping/`.
- **Consequences:** Specs record intent and evidence (`file:line`), never
  session text or secret values. Exposure triggers the SECv1 incident path.
- **Related:** `09-housekeeping/`, NFR-004

## Normative Statements (RFC 2119)

- A decision that contradicts an Accepted ADR MUST supersede it with a new
  ADR rather than edit history silently.
- ADR consequences that name a gap MUST link a milestone in
  `11-implementation-plan/`.

## Open Questions

- Bundling libffi per platform versus documenting it as a prerequisite.

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial ADRs ADR-001..ADR-006 | Initial authoring from code and project history |
