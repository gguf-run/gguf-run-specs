# gguf-run Specifications

Normative product specifications for [gguf-run](https://github.com/gguf-run/gguf-run),
authored with the SPECv1 engine. This repository is the source of truth for what
the system MUST do; the source repository is the source of truth for how it does it.

## Index

| Folder | Contents |
|---|---|
| `01-product-vision/` | Problem, opportunity, personas, success metrics, org structure |
| `02-prd/` | Goals, non-goals, user stories, acceptance criteria, stakeholder register |
| `03-architecture/` | Components, boundaries, data flow, deployment topology |
| `04-adrs/` | Architecture decision records |
| `05-requirements/` | Functional (FR) and non-functional (NFR) requirements |
| `06-schemas/` | Data, configuration, and API schemas |
| `07-sdlc/` | Lifecycle phases, gates, branching model, release process |
| `08-code-conventions/` | Naming, formatting, linting, review standards |
| `09-housekeeping/` | Dependency cleanup, secret rotation, log retention, branch pruning |
| `10-script-helpers/` | Normative script helpers and their flags |
| `11-implementation-plan/` | Milestones, dependencies, traceability, rollback |

## RFC 2119 Legend

| Keyword | Meaning |
|---|---|
| MUST / REQUIRED / SHALL | Absolute requirement |
| MUST NOT / SHALL NOT | Absolute prohibition |
| SHOULD / RECOMMENDED | Strong recommendation; valid reasons MAY exist to ignore |
| SHOULD NOT / NOT RECOMMENDED | Strong recommendation against |
| MAY / OPTIONAL | Truly optional |

Capitalized keywords are normative. Lowercase variants are not normative and
MUST NOT be used for requirement statements in this repository.

## Operating Model

This project follows GHW (topic branches from `development`, PRs into
`development`, no rebase, SemVer tags on `main`), Vibe Leading (Pilot,
Mission Scripts, HUD telemetry, IRA-scored phases), and SECv1 (zero-exposure
secret handling). See `07-sdlc/` and `09-housekeeping/`.
