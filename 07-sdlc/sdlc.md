# SDLC — gguf-run

## Scope

Lifecycle phases, entry/exit criteria, branching model (GHW), approval
gates per folder, and the release process. Vibe Leading operation wraps the
engineering flow: a Mission Script states intent, agents execute on topic
branches, HUD telemetry (CI status, release state) replaces status meetings,
and phases close with a Checklist verification (IRA scoring).

## Phases

| # | Phase | Entry criteria | Exit criteria |
|---|---|---|---|
| 1 | Mission | Intent stated (one goal, constraints first) | Mission Script issued: outcome, constraints, acceptance, verification |
| 2 | Topic branch | `development` fetched; branch `feature/<topic>` / `fix/<topic>` / `bugfix/<topic>` created | Work committed on the topic branch only |
| 3 | Pull request | Branch pushed | PR open into `development` with title, findings, verification evidence |
| 4 | CI + review | Required checks configured | Checks green; mergeable CLEAN; Pilot approval when the change touches MUST-level normatives in `01`/`02`/`05` |
| 5 | Merge to development | Phase 4 exit met | Merge commit on `development`; topic branch deleted |
| 6 | Release promotion | `development` verified green | Release PR `development` → `main` merged |
| 7 | Tag + publish | `main` at release commit | Annotated SemVer tag pushed; Docker publish run green; module proxy resolves the version |

## Branching Model (GHW)

- `main` and `development` MUST NOT receive direct commits. Exception: an
  explicit maintainer instruction (for example an emergency fix) MAY bypass
  topic branches, and the bypass MUST be acknowledged in the commit/PR text.
- Topics MUST branch from `development`.
- `development` → `main` promotion MUST use a release PR.
- Rebase MUST NOT be used; integration MUST use merge commits
  (`git pull` without `--rebase`).
- Topic branches MUST be deleted after merge (local and remote).

## Approval Gates (who MAY approve changes per folder)

| Folder | Drafter | Approver required before merge |
|---|---|---|
| `01-product-vision/`, `02-prd/`, `05-requirements/` | Logic Navigator / agent | Pilot review (normative-level changes) |
| `03-architecture/`, `04-adrs/`, `06-schemas/` | Ops Mechanic / agent | Pilot review for new ADRs and schema versions |
| `07-sdlc/`, `08-code-conventions/`, `10-script-helpers/` | Ops Mechanic / agent | Pilot review |
| `09-housekeeping/` | Risk Spotter / agent | Pilot review (SECv1 changes) |
| `11-implementation-plan/` | Logic Navigator / agent | Pilot review for milestone commitments |

Autonomous merge rule: a PR into `development` whose required checks pass,
whose merge state is CLEAN, and whose diff touches no MUST-level normative
text MAY merge without waiting for explicit human approval. The Pilot
authorization for autonomous merging of compliant PRs is standing policy.

## Release Process (SemVer)

- PATCH: bug fixes, refactors, documentation, CI changes.
- MINOR: new features, non-breaking changes.
- MAJOR: breaking changes to CLI, library API, or schemas.
- Release: merge release PR → annotated tag `vMAJOR.MINOR.PATCH` on `main`
  → push tag → verify CI on `main`, Docker publish, and Go module resolution.
- Integration tags `vMAJOR.MINOR.PATCH-dev.N` on `development` MAY mark
  pre-release checkpoints.

## Normative Statements (RFC 2119)

- New work MUST NOT land directly on `main` or `development` (GHW exception above applies).
- A release MUST NOT be tagged before its CI run on `main` is green.
- Rebase MUST NOT be used in this repository.
- A phase MUST close with its Verification evidence recorded on the PR.

## Open Questions

- Review requirement count: currently 0 approvals with required checks;
  revisit after the first release cycle under protection.

## Change Log

| Date | Author | RFC 2119 level changed | Rationale |
|---|---|---|---|
| 2026-12-30 | SPECv1 engine | Initial statements | GHW adoption recorded with approval gates |
