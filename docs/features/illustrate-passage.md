---
kind: feature
status: active
last_verified: 2026-12-15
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

On a rerun, update the existing illustration in place. The agent runs `diagram-check --write` on the source, then `diagram-check --check-stale` on the source and the document. Alt text shorter than 20 characters, after leading and trailing whitespace is removed, fails. An aspect ratio above 4 fails. `--check-stale` also fails on a missing sibling SVG, a committed `plantuml-src` marker that differs from the fresh render, or different text labels. When the committed SVG has no `plantuml-src` marker and `render-versions.txt` matches this machine, it also fails if the bytes differ after every `<?plantuml ... ?>` instruction is removed. Identical bytes pass. If a required image cannot be rendered or inspected, keep the passage readable and report the incomplete illustration. The flag list is in [How a picture is checked](README.md#how-a-picture-is-checked).
