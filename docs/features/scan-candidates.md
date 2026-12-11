---
kind: feature
status: active
last_verified: 2026-12-11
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

A scan can conclude that every question is already covered. Embedding a selected picture takes a separate request.
