---
kind: archive
status: retired
created: "2026-12-06T12:48:33Z"
created_at: "2026-12-06T12:48:33Z"
owner: "agent:claude"
branch: "main"
scope: "close-wcd-pe"
worktree: "/mnt/work/projects/agent-practice-diagramming"
base_commit: "e12f650"
supersedes: ""
handoff_reason: "stopping"
host: "claude-code"
---

# Handoff: overnight maintenance of agent-practice-diagramming, closed at owner shutdown

> **Retired. The maintenance work is complete and no successor handoff is needed.**

## Goal

Owner-authorized overnight maintenance: audit docs, architecture docs, diagrams and build config, fix concrete gaps, clean up only safe branches and worktrees, and push verified work to `sengine-team/agent-practice-diagramming`.

## Done

All of this is committed and pushed. `origin/main` was at `e12f650` before this handoff commit.

- `f20f660`: re-rendered `docs/architecture/diagrams/check-gate.svg`, the only architecture SVG that did not match a fresh render. It lacked the embedded PlantUML source; its visible text was already identical. Also fixed the architecture page, which still said diagram comments cite "files and lines" instead of files and recipes. This push also carried the earlier handoff commit `18e690b`.
- `3aee761`: the `guides` case in `tests/check-render.sh` now also covers `docs/architecture/README.md`. It re-renders the six SVGs and fails when their text labels differ from the committed files. A changed title in `install-flow.puml` made it fail, and restoring the file made it pass. The `tests` module went from 258 to 259 of its 280-line budget. No budget change was needed.
- `e12f650`: retired the completed 2026-12-03 handoff to `docs/_archive/handoff/` with `agent-practice-docs handoff retire`, in a temporary worktree that was then removed. The banner says the work is complete, because no successor handoff existed.
- The git-cleanup report found nothing to reap. `main` is the only branch and worktree, and there are no stashes. `just clean` cleared finished scratch runs.
- Tracked files and history were screened for credentials and personal identifiers. Nothing was found, and commits use only the GitHub noreply address.

## Not yet done

- The render test compares text labels only, so an SVG that differs in other ways, such as missing embedded source, is not caught. Left as is on purpose.
- The checkout's mise config is still untrusted. The owner never asked for a persistent `mise trust`.

## Failed approaches

- Plain `just ci` outside the dev mise environment fails 2 tests with a mise java shim error. This is the documented untrusted-config case in `docs/install.md`, not a bug.
- A new worktree inherits the untrusted mise config, so commands there failed until `MISE_TRUSTED_CONFIG_PATHS` named the worktree path.

## Key decisions

- The architecture check reuses the existing `guides` label comparison instead of a byte comparison. It costs 2 lines and catches a source change that was never re-rendered.
- No tombstone was written to `docs/context/decisions.md`, which does not exist. The archived handoff keeps the full record.

## Current state

- `mise -E dev exec -- just ci` exits 0. Lint is clean and 9 of 9 tests pass. The docs check and Sprawl report 0 failures, 4 warnings and 1 advisory, which do not block in observe mode.
- The warnings are three modules near their budgets: `renderer-setup` at 118 of 120, `scratch` at 128 of 140 and `tests` at 259 of 280. The fourth is the `skill-references` scope warning. The advisory is an orphan warning for the archived handoff, which is expected.
- The working tree was clean before this handoff. No scheduled wakes or background jobs were created.

## Pointers

- `docs/architecture/README.md`, `docs/architecture/diagrams/`
- `tests/check-render.sh`, `tests/agent-practice-diagramming_spec.sh`
- `docs/_archive/handoff/2026-12-03-130819-diagramming-sprawl-docs-upgrade.md`
- `agent-practice-sprawl.toml`, `docs/contributing.md`, `docs/install.md`

## Resume steps

1. Run `git status` and `git log --oneline -4`, and confirm `main` matches `origin/main`.
2. Run `mise -E dev exec -- just ci` and confirm 0 failures.
3. Ask the owner what to do next. There is no queued task.

## Setup & warnings

- Run the gate with `MISE_TRUSTED_CONFIG_PATHS` set to the checkout path, or after `mise trust`.
- The untracked `.env.just` sets `BUILD_SCRATCH_ROOT` and `SHELLSPEC` for this machine. A fresh worktree does not have it.
