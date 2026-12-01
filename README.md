---
kind: guide
status: active
last_verified: 2026-11-30
---

# Agent Practice Diagramming

See what your agent plans to do before it changes anything. Ask it to draw a proposed change, trace a failure, or compare two designs. A picture makes it easier to spot a wrong assumption, a missing handoff, or a dependency you need to resolve.

Agent Practice Diagramming is part of the Agent Practices family. The plugin has three skills. It renders PlantUML locally and gives you the picture and its editable `.puml` source. The source can name the code, tests, or docs behind the picture, so you can check a claim and revise the diagram as the work changes.

> “Show me what happens if I copy this photo into an album or move it there. Show both outcomes before changing any files.”

![Copying leaves beach.jpg in Downloads and adds a copy to Trip / July 12. Moving it leaves the photo only in Trip / July 12.](examples/agent-conversation/photo-choice.svg)

[Diagram source](examples/agent-conversation/photo-choice.puml)

## Get started

[Install and try your first diagram](docs/install.md). The guide covers Claude Code, Codex, Grok, and Antigravity on Linux, macOS, or Windows through WSL 2. Use mise for the pinned renderer tools, or use Java and Graphviz from system packages. The shell installer works without Just.

## Choose a skill

| What you need | Skill |
| --- | --- |
| A picture in chat or for a handoff that answers one question | [`explain-with-plantuml`](plugin/skills/explain-with-plantuml/SKILL.md) |
| A source-checked picture and alt text beside a specific paragraph | [`illustrate-doc`](plugin/skills/illustrate-doc/SKILL.md) |
| A ranked list of passages in a repo that would benefit from a diagram | [`scan-diagrams`](plugin/skills/scan-diagrams/SKILL.md) |

Start with the question a reader needs to answer. The [usage guide](docs/usage.md) has ready-to-use prompts and worked examples. The [diagram guide](plugin/skills/illustrate-doc/references/diagram-guide.md) helps you choose a notation.

## How it fits with the other Agentic tools

Agent Practice Diagramming runs on its own. When you use the tools together, each has a separate role.

| Tool | Where it fits |
| --- | --- |
| [Agent Practice Architecture](https://github.com/sengine-team/agent-practice-architecture) | During design, it can hand the diagramming skill a reader question, the current proposal, and supporting evidence. The picture goes back into the design discussion. |
| [Agent Practice Builds](https://github.com/sengine-team/agent-practice-builds) | Its conventions help put render, test, and cleanup commands behind shared `just` recipes. This checkout uses those conventions for its contributor checks. |
| [Agent Practice Docs](https://github.com/sengine-team/agent-practice-docs) | When a diagram goes into a project guide, its Markdown page can be indexed and its links checked as part of the project's documentation workflow. This checkout runs that check with `just docs`. |
| [Agent Practice Sprawl](https://github.com/sengine-team/agent-practice-sprawl) | It reports source growth and boundary findings against a repo's budgets. This checkout uses its `agent-practice-sprawl` command in the contributor gate. |
| [Agent Practice Writing Code](https://github.com/sengine-team/agent-practice-writing-code) | It offers language skills and optional hooks for code changes, including POSIX shell checks for launchers like ours. |

For the check commands and tool versions used here, see the [contributor guide](docs/contributing.md).

## Use another agent

Give the agent access to the checkout and the [usage guide](docs/usage.md#use-the-skills-directly). The guide shows which skill directories to copy for a manual install.

## License

The original Agent Practice Diagramming code, skills, and documentation are licensed under the [Apache License 2.0](LICENSE). The standalone plugin includes a [copy of that license](plugin/LICENSE).

The bundled JAR is the upstream PlantUML MIT build. Its libraries and icons carry their own terms. See the [PlantUML notice](plugin/skills/explain-with-plantuml/runtime/LICENSE-PlantUML), [source record](plugin/skills/explain-with-plantuml/runtime/SOURCE), and [standard-library inventory](plugin/skills/explain-with-plantuml/runtime/NOTICE-PlantUML-stdlib).
