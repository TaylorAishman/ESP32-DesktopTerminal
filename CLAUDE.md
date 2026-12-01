# Project guide for agents

Keep this file short. It is a map; details live in the files it points to.

## Commands

- Full check (t1): `CHECK_T1` in `.devteam/config`. `/devteam:check` runs it; `/devteam:check t0` runs the per-step check.
- Run the simulator: `cargo run -p dt-sim`; firmware: `cd firmware && cargo build --release` (esp toolchain; `DT_ALLOW_EXAMPLE_CONFIG=1` without secrets)
- Run one test: `cargo test -p <crate> <name>`

## Where things are

- `docs/reference/` - seed documents chosen by a human. Agents never edit them and, after the digest exists, never read them.
- `docs/reference/digest/` - the digest of those documents: `QUICKREF.md` (topic -> card), `cards/` (formulas, constants, required behaviours, with item IDs), `sources/` (every item with its locator). Cite item IDs (`S1-F03`). Only the digester edits it.
- `GLOSSARY.md`, `docs/adr/` - domain terms and settled decisions, if present.
- `docs/design/<slug>/` - `decisions.md`, `standards.md`, `architecture.md`, `requirements.md`, `guardrails.md`, `plan.md`. Read them before changing a component.
- `REVIEW.md` - review rules. Agents do not edit it.
- `.devteam/config`, `.github/workflows/` - checks and CI. Only the integrator edits them.
- `.devteam/worktrees/`, `.devteam/state/` - agent worktrees, logs, digests of landings, metrics. Not committed.

## Pipeline

`/devteam:run <slug> <goal>` runs every stage and repeats until everything has landed or a human is needed:

| # | Stage | Output |
| --- | --- | --- |
| 0 | Digest references | `docs/reference/digest/` |
| 1 | Questions | `decisions.md` |
| 2-6 | Standards, architecture, requirements, guardrails, plan | one commit each on `design/<slug>` |
| 7 | Guardrail chain | lint config, architecture tests, CI jobs |
| 8 | Build | `chain/<slug>/<chain>`, one commit per step: tests from a tester, code from an implementer |
| 9 | Review | structured git note per chain |
| 10 | Integrate | `integration/<slug>`, CI |
| 11 | Land | one merge per chain on the default branch |

Single stages: `/devteam:design`, `/devteam:build`, `/devteam:integrate`, `/devteam:land`, `/devteam:status`.

## Rules

- One step, one commit, inside the step's Files. Anything else is reported, not changed.
- Every commit passes the check, so it can be reverted alone.
- Fix the code, not the check. Never skip or weaken a test.
- Follow `docs/design/<slug>/standards.md`. Formulas and constants come from digest cards, cited by item ID.
- Knowledge goes in the repository (design docs, digest, this file), not in chat.
- Output: results, tables, commands and status. No narrative.
- Language: plain technical English - short common words, short active sentences, one meaning per word, no stock metaphors (ASD-STE100 and Orwell's six rules; full list in `.claude/output-styles/engineering.md`).

## Conventions

Rust 2021, MSRV 1.82. `cargo fmt`, clippy with `-D warnings`. `unsafe` only in `firmware/dt-hal` (`scripts/check-unsafe.sh`). Mark slow, networked or timing tests `#[ignore]`; they run in the T3 CI job.
