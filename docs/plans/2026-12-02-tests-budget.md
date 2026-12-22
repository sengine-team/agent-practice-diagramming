---
kind: plan
status: active
last_verified: 2026-12-02
---

# Keep the tests module at its 280-line budget

## Goal

Keep the `tests` module at 280 lines instead of redesigning it. Its budget went from 71 to 116 on 2026-11-29 and from 116 to 280 on 2026-12-01. Agent Practice Sprawl reports `redesign-due tests` when a budget rises twice within 30 days. The nine behavior tests and their fixtures stay as they are, at 258 lines.

On 2026-12-02 the agent asked whether the owner's approval also covered keeping the `tests` budget instead of redesigning the module. The owner answered:

Owner approved redesign of tests: 2026-12-02: "yes"

## Architecture

No change. The ShellSpec spec runs the `check-*.sh` scripts in `tests/`. Cutting them back to 116 lines would remove about 140 lines of behavior coverage.

## Tech Stack

ShellSpec and POSIX sh, unchanged.

## Global Constraints

Raise the `tests` budget again only with new owner approval.

## Complexity budget

| Item | Budget | Planned | Over by | Reason |
| --- | --- | --- | --- | --- |
| New modules or packages | 0 | 0 | 0 | |
| New external services or daemons | 0 | 0 | 0 | |
| New protocols or wire formats | 0 | 0 | 0 | |
| New abstraction layers or wrappers around a framework | 0 | 0 | 0 | |
| New lines, estimated | 0 | 0 | 0 | |

## Library search

not needed: the plan records a budget decision and changes no code
