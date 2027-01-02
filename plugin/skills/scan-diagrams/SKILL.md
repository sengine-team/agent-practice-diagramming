---
name: scan-diagrams
description: Use when asked to scan a repository for diagram opportunities and recommend passages to illustrate. Read-only recommendations only; do not render or edit documents (use illustrate-doc or explain-with-plantuml instead).
---

# Find passages that need a diagram

Read the root README and relevant documentation within the requested repository or subtree. Follow references into handlers, commands, configuration, queues, state definitions and tests. Look for a boundary readers must infer, a handoff spread across files, an alternate path, or a transition whose trigger is hard to find.

Return a short ranked list. For each candidate give the document and heading, a reader question, a diagram kind, the source locations supporting it and the reading difficulty the picture would resolve. Check existing images first and identify any that already answer the question. Set `skill_dir` to the absolute directory containing this SKILL.md and run `"$skill_dir/../explain-with-plantuml/scripts/diagram-check" --check-stale <docs-or-diagrams-dir>` without `--write`. That read-only pass flags a missing sibling SVG, a committed `plantuml-src` marker that differs from the fresh render, or text labels that differ. When the committed SVG has no `plantuml-src` marker and `render-versions.txt` matches this machine, it also flags bytes that differ after every `<?plantuml ... ?>` instruction is removed. Identical bytes pass. It also flags alt text shorter than 20 characters after leading and trailing whitespace is removed (`--min-alt`), a broken relative link, an unexpanded macro, an aspect ratio above 4 (`--max-aspect`), or an invalid include. `--no-render` skips PlantUML. `--allow-no-comments` accepts a source with no comments. `--plantuml CMD` selects the launcher. If none of the candidates adds information beyond the prose, say so.

The scan ends with recommendations. To illustrate a selected passage, pass its document and question to `illustrate-doc`.

## Rank passages by the question left open

Suppose a reader of the fictional Field Notes manual asks, “Import finished. Where are my counts?” Compare two passages with their images hidden. The install passage gives a choice the reader can make from the first paragraph. A released version comes from the catalog. A team build loads from a folder. The import passage asks the reader to connect two events. The worker saves counts when the import finishes, but the editor displays them when the reader next opens the same notebook.

For that question, rank the import passage first. A sequence can show who writes the counts and what triggers the later read. An install decision flow would help someone choosing a build, but it cannot answer when the counts appear. Now restore the images and follow the import sequence to the sidebar. If the existing picture and its text alternative both identify the notebook and the trigger, report the question as covered. Recommend a revision only if you can name the missing step.

## Decide whether host differences need a diagram

A reader asks which install command to run for their agent. In this checkout, scan the “Install the plugin” table in `docs/install.md` against the host cases sourced from `scripts/install/`. The reader already knows their host and needs one copyable command. A four-branch diagram would repeat the lookup and leave the reader navigating from a box back to the command. Keep the table.

Now change the question to “Did Codex try to add the plugin after registration failed?” Follow the Codex calls in `scripts/install/codex.sh` and check `tests/test_install.sh`. Its stub host returns 17 when marketplace add is attempted. The installer exits 1, and the call log contains the marketplace add but not `codex plugin add`. One sentence beside the two commands explains which error to investigate. Reserve a sequence for a question that needs more than this single dependency. The stub checks command routing and exit behavior. To claim that a host actually loaded the plugin, look for evidence from that host.
