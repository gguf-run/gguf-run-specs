# Schemas — gguf-run

## Scope

Versioned data, configuration, and API schemas consumed or produced by
gguf-run. Each schema declares its serialization format and version.

## SCHEMA-CGP-1: `.cgp` package manifest (`cognitive.json`)

- Format: JSON inside a gzipped tar archive; manifest version carried by the
  `version` field. Evidence: `ggufrun/cgp.go:39` (CgpManifest),
  `ggufrun/cgp.go:25` (GgufRef).

| Field | Type | Required | Meaning |
|---|---|---|---|
| `name` | string | yes | Package name |
| `version` | string | yes | Package version |
| `description` | string | no | Human description |
| `author` | string | no | Author identifier |
| `license` | string | no | License identifier |
| `min_cognitiveos_version` | string | no | Minimum CognitiveOS version |
| `dependencies` | string[] | no | Dependency package names |
| `runtime.mcp_servers` | string[] | no | MCP server names |
| `runtime.memory_mb` | int | no | Memory guidance in megabytes |
| `runtime.capabilities` | string[] | no | Capability identifiers |
| `weights.remote.source` | string | yes* | Reference origin |
| `weights.remote.model_id` | string | no | Hub model identifier |
| `weights.remote.url` | string | yes* | Direct GGUF download URL |
| `weights.remote.filename` | string | yes* | GGUF file name |
| `weights.remote.quant` | string | no | Quantization label |
| `weights.remote.size_bytes` | int64 | no | Expected size |
| `weights.remote.sha256` | string | no | Expected SHA-256 |
| `prompts` | string[] | no | Bundled prompt identifiers |
| `tools` | string[] | no | Bundled tool identifiers |
| `checksum.sha256` | string | no | Manifest checksum |

`*` required when `weights.remote` is present. Unknown fields MUST be
ignored by readers (forward compatibility).

## SCHEMA-CONFIG-1: Environment variables

Format: process environment. Version: 1 (names are the contract).

| Variable | Effect |
|---|---|
| `XDG_CACHE_HOME` | Base for model and library caches (fallback `~/.cache`) |
| `GGML_BACKEND_PATH` | Explicit GGML CPU backend library path |
| `LD_LIBRARY_PATH` | Additional library search dirs consulted by the loader |
| `HOME` | Cache base fallback when `XDG_CACHE_HOME` is unset |

Secrets MUST NOT be placed in these variables (SECv1); a future hub token
variable MUST be passed onward via stdin pattern only (see
`09-housekeeping/`).

## SCHEMA-API-1: HTTP completions API (planned)

Format: JSON over HTTP, OpenAI-compatible subset. Version: v1alpha —
endpoint currently returns HTTP 501 (FR-004 gap). The delivered contract
MUST define, before first release of the endpoint: request fields `model`,
`prompt`/`messages`, `max_tokens`, `temperature`, `stream`; response fields
`choices[].text` or `choices[].message.content`, `usage`; error shape
`{"error": "..."}` matching the current 501 body. `GET /health` returns
HTTP 200 with body `ok` today.

## SCHEMA-HUB-1: Consumed search results

Format: JSON produced by the `finder` library (`Result{modelId, modelName,
files[]}`). The normative definition lives in finder-specs `06-schemas/`;
gguf-run MUST consume it without depending on fields beyond those three.

## CLI Stream Contract

- stdout: generated text only (single-shot and interactive replies).
- stderr: diagnostics, download progress, backend logs.
- Exit code 0: generation completed (including EOS stop). Non-zero: usage,
  resolution, load, or generation failure with the cause on stderr.

## Normative Statements (RFC 2119)

- Readers MUST ignore unknown manifest fields.
- Writers MUST emit `name`, `version`, and a complete `weights.remote` when
  packaging a remote reference.
- The HTTP API MUST NOT be documented as delivered until SCHEMA-API-1 leaves
  v1alpha through an ADR-backed revision here.

## Open Questions

- Does SCHEMA-CGP-1 gain a `schema_version` field at v2, or does `version`
  remain package-only?

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial SCHEMA-CGP-1/CONFIG-1/API-1/HUB-1 | Authored from `ggufrun/cgp.go` and CLI behaviour |
