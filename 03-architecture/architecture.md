# Architecture — gguf-run

## Scope

Components, boundaries, data flow, and deployment topology of gguf-run.
Citations give `file:line` evidence in the source repository at authoring
time (branch `development`, post v0.8.2).

## Component Diagram

```mermaid
flowchart LR
    U[Operator / script] --> CLI[CLI main.go]
    CLI --> RES[Model resolver]
    RES --> FIND[Search via finder package]
    RES --> DL[Download + cache]
    DL --> CACHE[(Model cache ~/.cache/gguf)]
    CLI --> RUN[ggufrun.Run / RunServer]
    RUN --> LLAMA[ggufrun/llama bindings]
    LLAMA -->|purego + libffi| LIB[(libllama + libggml + CPU backend)]
    LIB --> MODEL[(GGUF model file)]
    RUN --> HTTP[HTTP server layer]
    PKG[ggufrun cgp packaging] --> CGP[(.cgp archive)]
```

## Components

| Component | Responsibility | Compute class | Storage class | Network class | Evidence |
|---|---|---|---|---|---|
| CLI (`main.go`) | Subcommands: run, server, list, pull, rm, package; legacy `-q`/`-m` flags | local process | none | none | `main.go:42` main, `main.go:101` runCmd |
| Model resolver | URL → `.cgp` file → `.cgp` dir → local file → HF search | local process | cache dir reads | HTTPS to Hugging Face | `main.go:409` resolveModel |
| Search (`ggufrun/finder.go`) | Delegates to `github.com/gguf-run/finder` | local process | none | HTTPS to Hugging Face | `ggufrun/finder.go:12` |
| Download/cache | Validates GGUF magic, reuses valid cache, streams downloads | local process | model cache | HTTPS to Hugging Face / arbitrary URL | `ggufrun/download.go:33` Download, `:17` IsValidGGUF |
| Inference bindings (`ggufrun/llama`) | purego + libffi calls into llama.cpp; tokenize, decode, sampling | local process (FFI) | none | none | `ggufrun/llama/ffi_calls.go:249` LoadModelFFI |
| Library loader | Embedded libs → system paths → HTTP auto-download; backend plugin loading | local process | `~/.cache/gguf/lib` | HTTPS to GitHub releases (glibc only) | `ggufrun/llama/loader_unix.go:26` LoadEmbedded, `ggufrun/run.go:233` loadBackendPlugins |
| HTTP server | `/health`, `/v1/completions`, `/v1/chat/completions` | local process | none | inbound HTTP | `ggufrun/run.go:128` ServeHTTP; completions return 501 at `ggufrun/run.go:160` |
| Packaging (`ggufrun/cgp.go`) | Builds `.cgp` tar.gz with `cognitive.json` | local process | output dir | none | `ggufrun/cgp.go:108` BuildCgp |

## Data Flow (run path)

1. Operator passes a model reference; the resolver classifies it (URL,
   `.cgp`, directory, local file, search query).
2. A validated GGUF file lands in the cache (magic-byte check on download
   and on cache reuse).
3. The loader extracts or finds libllama, registers C symbols (with fallback
   names), loads GGML backend plugins, then initializes backends *before*
   model load.
4. Params come from the library's own `llama_*_default_params` — never from
   hand-mirrored structs — and cross the FFI boundary by value through libffi.
5. Tokenize (vocab handle, not model handle, on current llama.cpp), prefill
   decode, then an autoregressive loop: logits → sample → detokenize →
   stream callback, until EOS, stop sequence, or token budget.

## FFI Boundary Rules (hard-won, normative in `05-requirements/`)

- Backend registry functions MUST come from the `libggml` handle — libllama
  carries a separate registry copy (`ggufrun/llama/bridge.go` openGgmlLib).
- Vocab-taking APIs MUST receive the vocab handle from
  `llama_model_get_vocab` when available (`ggufrun/llama/model.go:95`).
- Batch `n_seq_id` MUST be a per-token array (`buildBatch` in
  `ggufrun/llama/model.go`); a single shared int32 caused the decode crash
  closed by the per-token fix.
- Struct-by-value params MUST be opaque buffers from `*_default_params`
  (`ggufrun/llama/ffi_calls.go:223` callDefaultParams), patched only at
  stable offsets.

## Deployment Topology

| Target | Form | Notes |
|---|---|---|
| Developer machine | `go install` binary | Needs libffi.so.8 at runtime today |
| Edge device | per-platform binary | Embedded libs are the target state (placeholders today) |
| Container | Docker image (Alpine + libffi + llama.cpp) | `Dockerfile` |

## Normative Statements (RFC 2119)

- The FFI boundary MUST NOT hand-mirror `llama_model_params` or
  `llama_context_params` layouts.
- Tokenize and vocab APIs MUST use the vocab handle when the loaded library
  provides `llama_model_get_vocab`.
- A model file MUST pass the GGUF magic check before use and before cache reuse.
- The loader MUST initialize GGML backends before loading a model.
- The HTTP completions endpoint MUST NOT be documented as delivered while it
  returns HTTP 501.

## Open Questions

- Bundle libffi per platform, or keep it a documented system prerequisite?
- When do embedded libraries replace the placeholder directories?

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial statements | Authored from source on `development` |
