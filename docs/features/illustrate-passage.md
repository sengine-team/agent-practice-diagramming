---
kind: feature
status: active
last_verified: 2026-12-11
actors: [human, llm]
surfaces: [skill]
---

# Illustrate a document passage

Add a checked illustration where a reader needs it.

## Agent Index

- **Kind:** feature
- **Status:** active
- **Read when:** Asking an agent to use `illustrate-doc`.

## Sub-features

- `feat.embed` (`human`, `llm` / `skill`) Add a checked illustration where a reader needs it.

## How to get to it

Ask an agent with the diagramming plugin to use `illustrate-doc`. Name the document, paragraph and reader’s question. A planner can pass those details after selecting a passage.

## Driving it

> Illustrate the last paragraph of the scratch manual.md. When does the reader see the counts, and where? Embed the sequence beside the paragraph and link its editable source.

Open the updated passage. The relative image link resolves to a new SVG. Follow the source link. Check its evidence against the paragraph.

Hide the image. Its text alternative still explains that the editor shows both counts in the sidebar when the reader next opens the same notebook.

## Gotchas

On a rerun, update the existing illustration in place. If a required image cannot be rendered or inspected, keep the passage readable and report the incomplete illustration.
