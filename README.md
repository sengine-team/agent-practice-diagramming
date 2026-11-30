---
kind: guide
status: active
last_verified: 2026-11-29
---

# Diagramming

Ask your agent to draw what it understood, show how something works, or compare two ways forward. The `explain-with-plantuml` skill turns the answer into a picture you can discuss in chat or keep as standalone documentation. Start with your question. You can ask in everyday language.

[Install Diagramming for your agent](docs/install.md)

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

Follow the [installation guide](docs/install.md) to install all three skills for Claude Code, Codex, Grok, or Antigravity. It includes the command for each host and a prompt to try in a fresh session.

## Set up PlantUML

The installed explanation skill includes PlantUML 1.2026.9 and its C4 library. Start your agent in the project where you want the diagram. The skill’s launcher reads and writes diagram files in that project.

With mise 2026.11.10 or newer on PATH, the first render installs OpenJDK 21.0.13.1 and Graphviz 14.1.2 into your mise cache. Later renders can run offline. On WSL 2, install mise in the Linux distribution where the agent runs. [Install mise](https://mise.jdx.dev/getting-started.html)

To try the bundled renderer yourself, run this from the checkout. The SVG appears beside the source.

```sh
plugin/skills/explain-with-plantuml/scripts/plantuml -tsvg examples/agent-conversation/photo-choice.puml
```

### Use existing tools or system packages

Without mise, the bundled launcher uses `java` and Graphviz’s `dot` from PATH. If you also want a `plantuml` command on PATH, run `just setup-plantuml` from the checkout.

Without Just, run `plugin/skills/explain-with-plantuml/scripts/setup-plantuml` directly. The installed explanation skill also carries this script.

Setup reuses a working PlantUML on PATH.

| Platform | Prerequisites |
| --- | --- |
| macOS with Homebrew | Run `brew install plantuml`. Homebrew includes Java and Graphviz. Then run the setup check. |
| Ubuntu or Debian, including WSL 2 | Install `default-jre-headless`, `graphviz` and `fonts-dejavu-core` with apt. Run setup inside the Linux distribution. |
| Other Linux distributions | Use the distribution's packages for Java 17 or newer, Graphviz, fonts and a SHA-256 utility. |

When PlantUML is missing or fails the render, setup copies the bundled JAR and checks its SHA-256 before running it.

Setup installs the launcher in `$HOME/.local/bin`. Put that directory first on the agent's PATH, for example with `export PATH="$HOME/.local/bin:$PATH"` before starting the agent.

Set `PLANTUML_PREFIX` to an absolute directory to use a different prefix. Setup preserves existing launchers at the destination.

Run the setup script with `--check` to verify the renderer on PATH with a C4 diagram.

[PlantUML installation guide](https://plantuml.com/starting) · [Official JAR release](https://github.com/plantuml/plantuml/releases/tag/v1.2026.9) · [Homebrew package](https://formulae.brew.sh/formula/plantuml)

## Use another agent

Give the agent access to the checkout.

For conversation or standalone diagrams, ask it to follow the [PlantUML explanation instructions](plugin/skills/explain-with-plantuml/SKILL.md). For document edits, use the [illustration instructions](plugin/skills/illustrate-doc/SKILL.md). For a survey, use the [scanning instructions](plugin/skills/scan-diagrams/SKILL.md).

For a manual install, copy the complete `explain-with-plantuml` skill directory, including `scripts/` and `runtime/`. To embed diagrams in documents, copy `illustrate-doc` alongside it. You can copy `scan-diagrams` on its own for surveys.

## Read the illustrated guides

The pilots use excerpts from Opinionated Builds revision `1b58b74fc827aba0a6e7d8e29b5d25a0056e8914`. Each editable diagram identifies its upstream evidence.

- The [Opinionated Builds install example](examples/opinionated-builds/install.md) traces four hosts to two installation routes. Its decision flow follows the upstream install recipe.
- The [hook manual](examples/opinionated-builds/manual.md) follows a reminder across two Antigravity events. Its sequence follows the hook registration and the code that saves and delivers the reminder.

## Run the repository checks

Open a shell with the contributor tools from the Diagramming checkout.

```sh
mise -E dev install
mise -E dev exec -- sh
just test
```

The suite renders the conversation diagrams, document pilots and four notation examples. It also checks the installation manifests and exercises scratch cleanup.

Use `just test --filter 'scratch cleanup' tests` for one case.

The recipes and tests use POSIX `sh`.

The dev environment adds ShellSpec, Perl 5, jq, xmllint, rsvg-convert, shfmt and ShellCheck. Add DocGraph and Sprawl to PATH, then run `just ci` or `just check` in the same shell for the full gate.

Set `BUILD_SCRATCH_ROOT` to an existing writable directory in an ignored `.env.just` to run tests there. Each run holds a lock on its own directory.

`just clean` removes this project’s marked, completed runs on that disk.

With no scratch setting, tests use the ordinary temporary directory and cleanup has nothing to remove.

Scratch uses Perl’s kernel file lock and the BSD/GNU `find -xdev -depth -delete` operation to keep cleanup on the run’s filesystem.

See the [agent instructions](AGENTS.md), [writing style](docs/process/writing-style.md) and [issue guide](docs/issues/README.md) for repository conventions.
