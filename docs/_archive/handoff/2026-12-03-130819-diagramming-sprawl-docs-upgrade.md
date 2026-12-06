---
kind: archive
status: retired
created_at: "2026-12-03T13:08:20Z"
owner: "agent:claude"
branch: "main"
scope: "diagramming-sprawl-docs-upgrade"
worktree: "/mnt/work/projects/agent-practice-diagramming"
base_commit: "5d66a73"
handoff_reason: "user_requested"
host: "claude-code"
created: "2026-12-03T13:08:20Z"
last_verified: "2026-12-06"
---

# Handoff: Agent Practice Sprawl and Docs upgrade, references and shared scratch scripts

> **Retired on 2026-12-06: the work is complete and no successor handoff was needed.** Its commits, up to `18e690b`, are on `origin/main`. The two follow-ups it lists outside this repo were offered but never requested.

## Goal

Move this repo to Agent Practice Sprawl and Agent Practice Docs. Keep every module far below 2,000 lines. Ship clear install and usage guides, architecture pictures, and on-demand skill references. Adopt the shared Agent Practice Builds scratch scripts.

## Done

All of this is committed and pushed to `origin/main`, up to `5d66a73`.

- Old Codex branches and worktrees were merged and removed. `main` is the only branch and the only worktree.
- The repo uses `agent-practice-sprawl.toml`, `.agent-practice-sprawl/baseline.json` and `agent-practice-docs.toml`. The old sprawl and docgraph setup is retired in this repo.
- Guides were rewritten from tested commands. `docs/architecture/` has six PlantUML pictures.
- The Salt wireframe material was imported from Agent Practice Architecture, and the `skill-references` module was added with a 250-line budget. Architecture removed its copies in its commit `9586d9d`.
- A reviewer pass on the references found 16 problems, all fixed in `149afe5`. The `-failfast2` behavior, the spacing settings and the Salt procedure bug were each checked by rendering.
- The shared scratch scripts were adopted from agent-practice-builds `ad97cc5` in `f5855d4`. The Perl lock helper is gone. The `scratch` budget went from 68 to 140 with owner approval. Builds then formatted its copy, in its commit `f60e84c`, so the scripts match except for the `project=` line.
- The owner approved keeping the `tests` budget at 280. The approval is recorded in `5d66a73`, and `redesign-due tests` cleared.

## Not yet done

- Nothing is in progress in this repo.
- Outside this repo, offered but never requested:
  - Retire the old sprawl and docgraph plugins, CLIs and state for other repos.
  - Run a persistent `mise trust` for this checkout.

## Failed approaches

- A subagent hit the skills line budget by packing paragraphs together. That was rejected because it hurt readability, and the budget was raised instead.
- Line-number citations in the `.puml` comments went stale quickly. They were replaced with file and recipe names.

## Key decisions

- Approved budgets:

  | Module | Budget |
  | --- | --- |
  | tests | 280 |
  | skills | 120 |
  | skill-references | 250 |
  | scratch | 140 |

- The redesign approval for `tests` quotes the owner's answer word for word: "yes". Agents never write approval lines themselves.
- Sprawl stays in observe mode.

## Current state

- `just ci` passes, with 9 of 9 tests and a clean strict docs check.
- Sprawl reports 0 failures and 5 warnings:
  - Three modules are near their budgets: `renderer-setup` is at 118 of 120, `scratch` at 128 of 140 and `tests` at 258 of 280.
  - The `scope skill-references` warning appears once, for the new module.
  - The `redesign-approval` warning appears once, for the new plan line.
- The working tree was clean before this handoff. This handoff commit is not pushed.
- `/mnt/build-scratch` holds one finished `agent-practice-diagramming.*` run, from the last gate. `just clean` removes it.
- `.scratch/` holds old local experiments. It is ignored by Git and not needed.

## Pointers

- `README.md`, `docs/install.md`, `docs/usage.md`, `docs/contributing.md`
- `docs/architecture/README.md`, `docs/architecture/diagrams/`
- `plugin/skills/explain-with-plantuml/references/`, `plugin/skills/explain-with-plantuml/examples/salt-patterns/`
- `agent-practice-sprawl.toml`, `docs/plans/2026-12-02-tests-budget.md`
- `scripts/with-build-scratch`, `scripts/clean-build-scratch`, `tests/check-scratch.sh`

## Resume steps

1. Run `git status` and `git log --oneline -3`. Push this handoff commit if the owner wants it on the remote.
2. Run `just ci` from the dev environment and confirm 0 failures.
3. Ask the owner what to do next. There is no queued task.

## Setup & warnings

- The repo's mise config is not trusted. Set `MISE_TRUSTED_CONFIG_PATHS` to the checkout path for a run, or run `mise trust` once.
- Run the gate as `mise -E dev exec -- just ci`.
- `.env.just` sets `BUILD_SCRATCH_ROOT` and `SHELLSPEC` for this machine.
- The old `sprawl@agent-plugins-local` and `sprawl@sprawl-local` plugins are disabled only for this repo, through a local-only `.claude/settings.local.json`.
