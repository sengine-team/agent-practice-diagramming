---
kind: guide
status: active
last_verified: 2026-11-29
---

# Diagramming

Ask your agent to draw what it understood, show how something works, or compare two ways forward. The `explain-with-plantuml` skill turns the answer into a picture you can discuss in chat or keep as standalone documentation. Start with your question. You can ask in everyday language.

## Work out a request with your agent

**You:** “Group my trip photos by day. Show me what will happen first.”

![Copying leaves beach.jpg in Downloads and adds a copy to Trip / July 12. Moving it leaves the photo only in Trip / July 12.](examples/agent-conversation/photo-choice.svg)

[Diagram source](examples/agent-conversation/photo-choice.puml)

**Agent:** “Should the original stay in Downloads?”

**You:** “Keep the originals. Call the new folder Holiday.”

![In the revised preview, beach.jpg stays in Downloads and the agent would put a copy in Holiday / July 12.](examples/agent-conversation/photo-plan.svg)

[Diagram source](examples/agent-conversation/photo-plan.puml)

The second picture carries both corrections. You can check the name and the location before asking the agent to change any files.

## Discuss a build decision

**Builder:** “I want to change cleanup. Can it remove an active test directory?”

![The test wrapper holds the directory lock while the test runs. Cleanup skips a busy directory. A later cleanup can acquire the lock, recheck the directory, and remove it.](examples/builder-discussion/cleanup-lock.svg)

[Diagram source](examples/builder-discussion/cleanup-lock.puml)

The lock explains why cleanup must skip a busy run. The source names the scripts and the test a builder can check before changing that behavior.

Other questions need different views. Use a deployment map for a rollout, a wireframe for a proposed screen, or a dependency diagram for a handoff.

## Illustrate a document or survey a repository

Give `illustrate-doc` a document and a reader’s question. It checks the answer against its sources and embeds the rendered diagram beside the relevant passage with a text alternative.

> Use illustrate-doc on examples/opinionated-builds/manual.md. When does Antigravity deliver the pytest reminder to the model?

For a repository-wide survey, ask for `scan-diagrams`. It returns candidate passages and reader questions.

## Install for your agent

Run the command for your host from the root of this checkout. You need Just and the host CLI. The plugin contains three skills.

Set up a local renderer before asking the agent to draw its first diagram.

| Host | Command |
| --- | --- |
| Claude Code | `just install claude` |
| Codex | `just install codex` |
| Grok | `just install grok` |
| Antigravity | `just install agy` |

Claude and Codex use this checkout’s local marketplace. Grok and Antigravity install the payload directory directly. The Grok recipe grants trust to the local plugin.

Start a fresh session, ask your question, and name a skill if you want a specific workflow.

## Set up PlantUML

Set up PlantUML from the checkout with `just setup-plantuml`.

Without Just, run `plugin/skills/explain-with-plantuml/scripts/setup-plantuml` directly. The installed explanation skill also carries this script.

Setup checks Graphviz and renders a C4 system diagram to SVG. The diagram shows a system's architecture. A working PlantUML on PATH needs no download.

| Platform | Prerequisites |
| --- | --- |
| macOS with Homebrew | Run `brew install plantuml`. Homebrew includes Java and Graphviz. Then run the setup check. |
| Ubuntu or Debian, including WSL 2 | Install `default-jre-headless`, `graphviz`, `fonts-dejavu-core`, `curl` and `ca-certificates` with apt. Run setup inside the Linux distribution. |
| Other Linux distributions | Use the distribution's packages for Java 17 or newer, Graphviz, fonts, curl and a SHA-256 utility. |

When PlantUML is missing or fails the render, setup downloads the official 1.2026.9 JAR and checks its SHA-256 before running it.

Setup installs the launcher in `$HOME/.local/bin`. Put that directory first on the agent's PATH, for example with `export PATH="$HOME/.local/bin:$PATH"` before starting the agent.

Set `PLANTUML_PREFIX` to an absolute directory to use a different prefix. Setup preserves existing launchers at the destination.

Run the script with `--check` to test the renderer already on PATH. For a picture you can open, run the following from the project root. The SVG appears beside the source.

```sh
plantuml -tsvg examples/agent-conversation/photo-choice.puml
```

[PlantUML installation guide](https://plantuml.com/starting) · [Official JAR release](https://github.com/plantuml/plantuml/releases/tag/v1.2026.9) · [Homebrew package](https://formulae.brew.sh/formula/plantuml)

## Use another agent

Give the agent access to the checkout.

For conversation or standalone diagrams, ask it to follow the [PlantUML explanation instructions](plugin/skills/explain-with-plantuml/SKILL.md). For document edits, use the [illustration instructions](plugin/skills/illustrate-doc/SKILL.md). For a survey, use the [scanning instructions](plugin/skills/scan-diagrams/SKILL.md).

If your agent imports skills, copy the entire directory of the skill you want, including any references.

## Read the illustrated guides

The pilots use excerpts from Opinionated Builds revision `1b58b74fc827aba0a6e7d8e29b5d25a0056e8914`. Each editable diagram identifies its upstream evidence.

- The [install guide](examples/opinionated-builds/install.md) traces four hosts to two installation routes. Its decision flow follows the upstream install recipe.
- The [hook manual](examples/opinionated-builds/manual.md) follows a reminder across two Antigravity events. Its sequence follows the hook registration and the code that saves and delivers the reminder.

## Run the repository checks

Run `just test` to render the conversation diagrams, document pilots and four notation examples. It also checks the installation manifests and exercises scratch cleanup.

Use `just test --filter 'scratch cleanup' tests` for one case.

The recipes and tests use POSIX `sh`.

Install ShellSpec, Just, PlantUML, Graphviz, Perl 5, jq, xmllint and rsvg-convert to run the suite. The full gate also needs shfmt, ShellCheck, DocGraph and Sprawl.

Run the full gate with `just ci` or `just check`.

Set `BUILD_SCRATCH_ROOT` to an existing writable directory in an ignored `.env.just` to run tests there. Each run holds a lock on its own directory.

`just clean` removes this project’s marked, completed runs on that disk.

With no scratch setting, tests use the ordinary temporary directory and cleanup has nothing to remove.

Scratch uses Perl’s kernel file lock and the BSD/GNU `find -xdev -depth -delete` operation to keep cleanup on the run’s filesystem.

See the [agent instructions](AGENTS.md), [writing style](docs/process/writing-style.md) and [issue guide](docs/issues/README.md) for repository conventions.
