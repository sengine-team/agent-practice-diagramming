---
kind: feature
status: active
last_verified: 2026-12-15
actors: [human, llm]
surfaces: [skill]
---

# Find passages that need a diagram

Rank passages by the reader question a picture could answer.

## Agent Index

- **Kind:** feature
- **Status:** active
- **Read when:** Asking an agent to use `scan-diagrams`.

## Sub-features

- `feat.rank` (`human`, `llm` / `skill`) Rank passages by the reader question a picture could answer.

## How to get to it

Ask an agent with the diagramming plugin to use `scan-diagrams`. Give the agent a repository or subtree and a reader question. You can then pass a selected heading and question to `illustrate-doc`.

## Driving it

> Scan the scratch Field Notes guide. Where would a diagram help a reader find the import counts? Check the existing pictures before recommending another.

The first recommendation names the “Read a Field Notes import summary” heading in manual.md. It proposes a sequence. It cites the worker’s save and the later read when the reader reopens the notebook.

The reply explains why that timing matters. The install guide already illustrates its catalog and local-folder choices. The scan leaves the guide and its images intact.

## Gotchas

A scan can conclude that every question is already covered. Before that conclusion, the agent runs `diagram-check --check-stale` on the docs or diagrams directory. It does not pass `--write`. The pass flags a missing sibling SVG, a committed `plantuml-src` marker that differs from the fresh render, or text labels that differ. When the committed SVG has no `plantuml-src` marker and a sibling `render-versions.txt` matches this machine, it also flags bytes that differ after every `<?plantuml ... ?>` instruction is removed. Identical bytes pass. It also flags alt text shorter than 20 characters after leading and trailing whitespace is removed, and an aspect ratio above 4. Embedding a selected picture takes a separate request. The flag list is in [How a picture is checked](README.md#how-a-picture-is-checked).
