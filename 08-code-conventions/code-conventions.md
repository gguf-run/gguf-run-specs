# Code Conventions — gguf-run

## Scope

Naming, formatting, linting, commit, and review standards for the Go
codebase and for specifications in this repository. Rules marked CI-enforced
run in `.github/workflows/ci.yml` today; the remainder are review-enforced
until tooling lands (milestone M8).

## Go Conventions

- Code MUST be `gofmt`-clean in every changed file. (CI gate: planned, M8.)
- Packages MUST stay small and named for their domain (`ggufrun`,
  `ggufrun/llama`, `finder` as a separate module).
- Exported identifiers MUST carry doc comments starting with the identifier name.
- Errors MUST be wrapped with `%w` at package boundaries and MUST name the
  failing operation (prefix style: `download: ...`, `finder: ...`).
- Diagnostics MUST go to stderr; generated text MUST go to stdout.
- FFI rules from `03-architecture/` are conventions here: default-params
  buffers (ADR-002), vocab handles (ADR-003), per-token batch arrays.
- Secret values MUST NOT appear in code, comments, logs, or test fixtures.
  Credential variable *names* MAY appear; values MUST NOT.

## Linting and CI (enforced today)

- `go vet ./...` MUST pass (CI).
- `go build ./...` with `CGO_ENABLED=0` MUST pass (CI).
- `go test ./...` MUST pass (CI; currently no test files — adding tests is
  REQUIRED for regression probes in milestone M8).
- `gofmt -l` clean on changed files SHOULD be enforced in CI (M8).

## Commit Conventions

- Subject: imperative, scoped prefix (`fix:`, `feat:`, `chore:`, `docs:`),
  one line, naming the change class.
- Body: findings (symptom, root cause), the change, and verification
  evidence (commands, probe outcomes). Evidence MUST be reproducible.
- One logical change per commit; topic branches carry their own commits into
  the PR (merge commit preserves them; no squashing away of evidence).

## Pull Request Standards

- Title mirrors the head commit subject.
- Body MUST state findings, change summary, and verification performed.
- Base MUST be `development` (topic PRs) or `main` (release PRs from
  `development` only).
- Required checks MUST be green and merge state CLEAN before merge.

## Specification Conventions (this repo)

- Normative keywords MUST be capitalized RFC 2119 forms; lowercase variants
  MUST NOT appear in requirement text.
- Every requirement MUST carry a unique ID and a Verification line.
- Code references MUST use `file:line` evidence gathered from the source repo.
- Session material MUST be distilled as intent only (ADR-006); verbatim
  session text MUST NOT appear.

## Normative Statements (RFC 2119)

- Changed Go files MUST be gofmt-clean.
- PR bodies MUST record verification evidence.
- Secret values MUST NOT be committed in any form.

## Open Questions

- Adopt `golangci-lint` in CI, or keep `go vet` + `gofmt` only?

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial statements | Codifies existing CI and commit practice |
