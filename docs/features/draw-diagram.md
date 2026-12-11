---
kind: feature
status: active
last_verified: 2026-12-11
actors: [human, llm]
surfaces: [skill]
---

# Draw a standalone diagram

Draw one answer in chat or a handoff.

## Agent Index

- **Kind:** feature
- **Status:** active
- **Read when:** Asking an agent to use `explain-with-plantuml`.

## Sub-features

- `feat.draw` (`human`, `llm` / `skill`) Draw one answer in chat or a handoff.

## How to get to it

Ask an agent with the diagramming plugin to use `explain-with-plantuml`. Give the agent the question and the facts it can use. A planner can also specify the diagram kind and whether it needs a rendered image.

## Driving it

> Using the scratch Field Notes manual, draw a standalone sequence showing when the sidebar gets the import counts. Put the source and SVG in the scratch chat directory.

Open the SVG. The worker saves added and skipped counts with the notebook. When the same notebook next opens, the editor reads the counts and displays them in the sidebar.

The reply gives that answer in text and links the fresh SVG and editable `.puml`. The source names the passage behind the arrows.

## Gotchas

An explicit request to render makes the image required. If rendering or inspection fails, the agent reports which check failed. An older SVG cannot establish that this run succeeded.
