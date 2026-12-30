# Housekeeping — gguf-run

## Scope

Recurring hygiene: dependency cleanup, secret rotation and handling
(SECv1), session-history hygiene, log retention, stale branch pruning, and
specification review cadence.

## Secret Handling (SECv1 adoption)

Zero-exposure rule: secret values MUST NOT appear in chat, prompts, command
arguments, logs, generated code, or durable documents — including this
repository. Inventory artifacts list names, classifications, and locations
only.

Credential classification (every credential, before use):

| Axis | Values |
|---|---|
| Origin | third-party (issued externally) / internal (issued by this project) / bootstrap (lets CI provision the rest) |
| Environment | dev / staging / prod; prod names carry `_PROD` and MUST fail the build when unset — no silent fallback |
| Owner/scope | one owner service, least-privilege scope, recorded rotation cadence |

Local store and extraction:

- Raw credentials live only under `.credentials/<project>/`, mode `600`
  files / `700` directories, excluded from git, Docker contexts, and CI
  artifacts. `.env` files with values MUST NOT be committed; committed
  `.env.*.template` files MUST be value-free with classification comments.
- Loading MUST use stream extraction into variables
  (`export NAME=$(sed -n ...)` / `$(cat ...)`), armed with trap-based
  `unset`, non-empty preflight asserts, and provider liveness checks that
  report only HTTP status or a boolean.
- Secrets MUST reach CLIs via stdin only (for example
  `printf %s "$NAME" | gh secret set NAME --repo <owner>/<repo>`), never as
  command-line arguments, and never with shell tracing enabled.
- Production/runtime secrets MUST be provisioned by CI from the CI secret
  store — never from a development shell against production.

Rotation cadence (starting policy):

| Class | Cadence |
|---|---|
| Bootstrap tokens | quarterly |
| Third-party vendor keys | semi-annually |
| Internal signing/session secrets | annually, and immediately on any exposure incident |

Exposure incident: stop secret-handling work, record an incident entry
(what, where, when — never the value), mark affected credentials for
rotation before further use. A release MUST NOT ship with an open exposure
incident on unrotated credentials.

Current project exposure profile: Hugging Face access is anonymous today
(no token in code); a future hub token MUST follow the rules above, named
without a value in any buffer, log, or spec.

## Session History Hygiene

- Session exports (`.sessions/`) MUST remain gitignored and MUST NOT be
  committed, attached to issues/PRs, or copied into specifications.
- Intent MAY be distilled into normative statements with code evidence
  (`file:line`); verbatim session text MUST NOT be reproduced.
- Contributors SHOULD treat any session-derived detail as sensitive until
  re-verified against source code.

## Dependency Cleanup

- `go.mod`/`go.sum` MUST be reviewed at each release; unused dependencies
  MUST be removed in the same topic branch that orphans them.
- GitHub Actions majors MUST be reviewed quarterly and on deprecation
  notices (the Node 20 → 24 forced migration is the precedent).
- llama.cpp library pins (Makefile, loader const) MUST be reviewed together
  at every populate-libs refresh (milestone M1) — divergent pins are drift.

## Log Retention

- CI run logs follow GitHub defaults; specs and PR bodies MUST quote only
  redacted, secret-free excerpts.
- Local probe logs MUST NOT contain credential values or session exports.

## Stale Branch Pruning

- Topic branches MUST be deleted on merge (remote automatically via PR merge
  option; local via `git branch -d` after pulling `development`).
- A monthly sweep SHOULD delete remote branches with no commits ahead of
  `development` older than 30 days (the pre-GHW husks are the backlog item).

## Specification Review

- Quarterly SPECv1 AUDIT (integrity, reliability, consistency, drift)
  SHOULD run; drift items MUST enter `11-implementation-plan/` as backlog
  with severities (Breach / Warning / Advisory).

## Normative Statements (RFC 2119)

- Secret values MUST NOT enter any repository, log, prompt, or specification.
- `.credentials/` MUST be ignored by git and by every Docker build context.
- Rotation MUST follow the cadence table absent an incident.
- Merged topic branches MUST be deleted.

## Open Questions

- First gitleaks-style name-only integrity scan: milestone M6.

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial statements | SECv1 adoption; cadence tables are starting policy |
