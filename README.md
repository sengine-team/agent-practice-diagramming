---
kind: guide
status: active
last_verified: 2026-11-29
---

# Diagramming

Give an agent a document and a reader’s question. The `illustrate-doc` skill checks the answer against its sources, draws it, and embeds the rendered diagram beside the passage with a text alternative.

> Use illustrate-doc on examples/opinionated-builds/manual.md. When does Antigravity deliver the pytest reminder to the model?

The agent chooses a C4 architecture view, sequence, decision flow or state diagram to suit the question. It checks the image at reading size and links the editable source. For a repository-wide survey, ask for `scan-diagrams`. It returns candidate passages and reader questions.

## Install for your agent

Run the command for your host from the root of this checkout. You need Just and the host CLI. The plugin contains two skills. Rendering uses the project’s renderer or a local PlantUML installation with Graphviz.

| Host | Command |
| --- | --- |
| Claude Code | `just install claude` |
| Codex | `just install codex` |
| Grok | `just install grok` |
| Antigravity | `just install agy` |

Claude and Codex use this checkout’s local marketplace. Grok and Antigravity install the payload directory directly. The Grok recipe grants trust to the local plugin. Start a fresh session, name the skill, and supply the document and question.

## Use another agent

Give the agent access to the checkout and ask it to follow the [illustration instructions](plugin/skills/illustrate-doc/SKILL.md) with your document and question. If your agent imports skill directories, copy the entire `illustrate-doc` directory, including its references. For a survey, give it the [scanning instructions](plugin/skills/scan-diagrams/SKILL.md).

## Read the illustrated guides

The pilots use excerpts from Opinionated Builds revision `1b58b74fc827aba0a6e7d8e29b5d25a0056e8914`. Each editable diagram identifies its upstream evidence.

- The [install guide](examples/opinionated-builds/install.md) traces four hosts to two installation routes. Its decision flow follows the upstream install recipe.
- The [hook manual](examples/opinionated-builds/manual.md) follows a reminder across two Antigravity events. Its sequence follows the hook registration and the code that saves and delivers the reminder.

## Run the repository checks

Run `just test` to render the pilots and the four notation examples, check the installation manifests, and exercise scratch cleanup. Use `just test --filter 'scratch cleanup' tests` for one case. The tests use Bats, Bash, Just, PlantUML, Graphviz, jq, xmllint and rsvg-convert. The full gate also needs shfmt, ShellCheck, DocGraph and Sprawl. Run it with `just ci` or `just check`.

On Linux, set `BUILD_SCRATCH_ROOT` to an existing writable directory in an ignored `.env.just` to run tests there. Each run holds a lock on its own directory. `just clean` removes this project’s marked, completed runs on that disk. With no scratch setting, tests use the ordinary temporary directory and cleanup has nothing to remove. Configured scratch uses util-linux flock and GNU coreutils.

See the [agent instructions](AGENTS.md), [writing style](docs/process/writing-style.md) and [issue guide](docs/issues/README.md) for repository conventions.
