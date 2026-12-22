---
kind: guide
status: active
last_verified: 2026-12-15
---

# Agent Practice Diagramming

Agent Practice Diagramming lets your coding agent draw a picture before it changes anything. Ask it to preview a change, trace a failure, or compare two designs. It renders the picture locally with PlantUML and gives you the image and its editable `.puml` source.

The plugin works with Claude Code, Codex, Grok and Antigravity on Linux, macOS, or Windows through WSL 2. It is part of the Agent Practices family.

> “Show me what happens if I copy this photo into an album or move it there. Show both outcomes before changing any files.”

![Copying leaves beach.jpg in Downloads and adds a copy to Trip / July 12. Moving it leaves the photo only in Trip / July 12.](examples/agent-conversation/photo-choice.svg)

[Diagram source](examples/agent-conversation/photo-choice.puml)

## Install in four steps

You need Git, the CLI of your agent, and either [mise](https://mise.jdx.dev/) or Java 17+ with Graphviz. The [installation guide](docs/install.md) covers each of these from scratch.

1. Sign in to GitHub with an account that can read the private repository, then clone it.

   ```sh
   gh auth login --hostname github.com
   gh repo clone sengine-team/agent-practice-diagramming
   cd agent-practice-diagramming
   ```

2. With mise, trust the two config files and fetch the pinned tools. With system Java and Graphviz, skip this step and [set the system-tools flag](docs/install.md#use-java-and-graphviz-from-system-packages).

   ```sh
   mise trust mise.toml
   mise trust plugin/skills/explain-with-plantuml/runtime/mise.toml
   mise install
   ```

3. Check that the bundled renderer works. It prints `Verified C4 rendering with plugin/skills/explain-with-plantuml/scripts/plantuml`.

   ```sh
   plugin/skills/explain-with-plantuml/scripts/setup-plantuml --check-bundled
   ```

4. Install the plugin. `sh install.sh` registers every agent CLI on PATH. Pass `--host` to install one host.

   | Agent | Command |
   | --- | --- |
   | Claude Code | `sh install.sh --host claude` |
   | Codex | `sh install.sh --host codex` |
   | Grok | `sh install.sh --host grok` |
   | Antigravity | `sh install.sh --host agy` |

## Draw your first diagram

Start a new agent session from the shell where step 3 passed, so the agent finds the same tools. Paste this prompt.

> Use explain-with-plantuml to show what happens if I copy a photo to an album or move it there. Show both outcomes before changing any photos.

The reply should show a picture like the one above, or link to the SVG if your agent cannot show images. It should also give a one-line answer and a link to the `.puml` source. If it does not, see [fix a setup or render problem](docs/install.md#fix-a-setup-or-render-problem).

## Choose a skill

| What you need | Skill | Example |
| --- | --- | --- |
| A picture in chat or a handoff that answers one question | [`explain-with-plantuml`](plugin/skills/explain-with-plantuml/SKILL.md) | [Preview a change](docs/usage.md#preview-a-change-in-chat) |
| A checked picture and alt text placed beside one paragraph of a document | [`illustrate-doc`](plugin/skills/illustrate-doc/SKILL.md) | [Put a picture beside a passage](docs/usage.md#put-a-picture-beside-a-passage) |
| A ranked list of passages in a repo that need a picture | [`scan-diagrams`](plugin/skills/scan-diagrams/SKILL.md) | [Find the next passage](docs/usage.md#find-the-next-passage-to-illustrate) |

## Read the guides

- The [installation guide](docs/install.md) covers each host, both renderer setups, updates, upgrading from the old `diagramming` plugin, removal and troubleshooting.
- The [usage guide](docs/usage.md) has a ready prompt for each skill, the files each one writes, and how to check the result. It also explains how to use the skills without a plugin host and how the plugin works with the other Agent Practices tools.
- The [contributor guide](docs/contributing.md) lists the repository checks. `just test`, `just check`, and `just ci` run `wait-for-cpu` once per invocation when that command is installed. Just 1.59.0 is pinned in `mise.toml`. The `diagram-check` module in `agent-practice-sprawl.toml` has a 723-line budget, approved on 2026-12-12.
- The [architecture overview](docs/architecture/README.md) shows how the parts fit together, with C4 and flow diagrams.

## License

The original Agent Practice Diagramming code, skills, and documentation are licensed under the [Apache License 2.0](LICENSE). The standalone plugin includes a [copy of that license](plugin/LICENSE).

The bundled JAR is the upstream PlantUML MIT build. Its libraries and icons carry their own terms. See the [PlantUML notice](plugin/skills/explain-with-plantuml/runtime/LICENSE-PlantUML), [source record](plugin/skills/explain-with-plantuml/runtime/SOURCE), and [standard-library inventory](plugin/skills/explain-with-plantuml/runtime/NOTICE-PlantUML-stdlib).
