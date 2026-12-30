# Product Vision — gguf-run

## Scope

This folder states why gguf-run exists, for whom, and the measurable
definition of success. It covers the `gguf-run` CLI and Go library
(`github.com/gguf-run/gguf-run`); the sibling `finder` product has its own
specifications repository.

## Problem

Finding, downloading, and running a GGUF model is a multi-tool manual
workflow: browsing a model hub by hand, choosing a quantization, installing
llama.cpp separately, and launching a subprocess binary. On edge devices and
in the CognitiveOS ecosystem this friction blocks first use and package
distribution.

## Opportunity

One command takes a user from a model name to a running model. A single
self-contained binary with embedded llama.cpp libraries removes the separate
install step. Lightweight `.cgp` packages give the CognitiveOS ecosystem a
distribution unit for model references.

## Target Personas

- **Edge Operator** — runs small quantized models on a laptop, phone-class
  device, or single-board computer and needs first inference with minimal setup.
- **CognitiveOS Integrator** — publishes and installs `.cgp` model packages
  through the CognitiveOS package manager.
- **Library Consumer** — embeds search, download, and inference in a Go program.
- **API Consumer** — calls a local HTTP inference server.

## Value Proposition

Search, download, and run GGUF models with llama.cpp in one command, with no
CGO toolchain at build time and no separate llama.cpp installation step.

## Success Metrics

- A clean machine reaches first generated token through one documented command.
- Release binaries cover Linux, macOS, and Windows on amd64 and arm64.
- Every release ships with passing CI (`go vet`, `go build`, `go test`).
- Session-derived defect classes (API drift, struct drift, batch shape) gain
  a regression test or a documented probe before release.

## Normative Statements (RFC 2119)

- The system MUST provide one-command execution from a model name, URL, local
  file, or `.cgp` package to a running llama.cpp session.
- The system MUST NOT require a CGO toolchain to build release binaries.
- The system SHOULD ship per-platform binaries with llama.cpp libraries
  embedded, so a supported platform needs no separate llama.cpp install.
- The system SHOULD resolve a search query to a Q4_K_M quantization when one
  exists.
- The system MAY distribute model references as `.cgp` packages.

## Open Questions

- Which llama.cpp release does each binary embed, and how is that version
  surfaced to the user? (Tracked in `11-implementation-plan/`.)
- Does the HTTP server enter the supported surface before or after embedded
  library population is automated?

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial statements | Initial authoring from code and distilled session intent |
