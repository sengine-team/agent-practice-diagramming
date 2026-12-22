---
kind: process
status: active
last_verified: 2026-12-15
---

# Diagramming features

Choose a skill prompt or the installer from the table.

| Feature | Result | Actors | Surfaces |
| --- | --- | --- | --- |
| [Draw a standalone diagram](draw-diagram.md) | A picture and a text answer in chat or a handoff | human, llm | skill |
| [Illustrate a passage](illustrate-passage.md) | A picture, alt text and source link beside a paragraph | human, llm | skill |
| [Scan for candidates](scan-candidates.md) | A ranked list of passages and the questions a diagram would answer | human, llm | skill |
| [Install the plugin from one script](install-plugin.md) | One staged copy, registered with the hosts you select | human | cli |

## Coverage

Complete for the three diagramming prompts and the installer. The checkout skills passed the [Field Notes exercise](../../.agents/skills/verify-app/SKILL.md) on 2026-12-11. The scan preserved the fixture. Both fresh sequence diagrams showed the sidebar timing. Both links resolved from the illustrated passage. The installer contract test passed the same day.

For host registration and runtime setup, see the [installation guide](../install.md).

## How a picture is checked

The three skills call [`diagram-check`](../../plugin/skills/explain-with-plantuml/scripts/diagram-check). With no path, and when `docs/diagrams` exists, that command checks `docs/diagrams`. Otherwise it requires a path and exits 2. Each name in the Flag column is a command-line option of that script.

| Flag | Effect |
| --- | --- |
| `--write` | After a clean render and inspection, writes the SVG beside the `.puml` |
| `--check-stale` | Fails when the sibling SVG is missing, when the committed SVG has a `plantuml-src` marker that differs from the fresh render, or when the text labels differ. When the committed SVG has no `plantuml-src` marker and a sibling `render-versions.txt` matches this machine, it also fails if the bytes differ after every `<?plantuml ... ?>` instruction is removed. Identical bytes pass. A missing versions file, or versions that differ from this machine, skips that byte compare |
| `--no-render` | Checks includes and source comments, then returns before PlantUML |
| `--allow-no-comments` | Accepts a source that has no PlantUML comments |
| `--max-aspect N` | Fails when the longer side divided by the shorter side is above N. The default is 4 |
| `--min-alt N` | Fails when the alt text, after leading and trailing whitespace is removed, is shorter than N characters. The default is 20. An empty alt fails. So does an alt whose whole trimmed text equals one of these words in any case: diagram, image, chart, figure, architecture, flow, svg, todo, or tbd |
| `--plantuml CMD` | Uses CMD instead of `scripts/plantuml` beside the checker, or `plantuml` on PATH |

`agent-practice-sprawl.toml` charters this script as the `diagram-check` module. The budget is 723 lines, approved by ap:ovr on 2026-12-12. The tests are `tests/diagram-check_spec.sh` and `tests/check-diagram-check.sh`.

`just test`, `just check`, and `just ci` depend on `_wait-cpu`. Just 1.59.0 runs that recipe once per invocation. It calls `wait-for-cpu` when the command is on PATH and skips the wait when the command is absent.
