---
kind: guide
status: active
last_verified: 2026-11-30
---

# Agent Practice Diagramming

Ask your agent to draw what it understood, show how something works, or compare two ways forward. The `explain-with-plantuml` skill turns the answer into a picture you can discuss in chat or keep as standalone documentation. Start with your question. You can ask in everyday language.

Agent Practice Diagramming is part of the Agent Practices family.

[Install Agent Practice Diagramming for your agent](docs/install.md)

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

## Explain an architecture

**Builder:** “Where does a search request go after it reaches the Kubernetes service?”

![In this example the Search service on port 80 routes requests to the Search API pod on port 8080.](plugin/skills/explain-with-plantuml/examples/kubernetes.svg)

[Diagram source](plugin/skills/explain-with-plantuml/examples/kubernetes.puml)

Pick a library for the relationship you need to explain. These examples use local includes in the shipped PlantUML JAR. Each describes a hypothetical system.

| Reader’s question | Library and editable example |
| --- | --- |
| Who uses the catalog? | [C4 system context](plugin/skills/illustrate-doc/references/diagram-guide.md) |
| Which application implements product search? | [ArchiMate](plugin/skills/explain-with-plantuml/examples/archimate.puml) |
| Which channel receives an accepted order? | [Enterprise Integration Patterns](plugin/skills/explain-with-plantuml/examples/messaging.puml) |
| Where does the thumbnail worker write its output? | [AWS](plugin/skills/explain-with-plantuml/examples/aws.puml), [Azure](plugin/skills/explain-with-plantuml/examples/azure.puml), [Google Cloud](plugin/skills/explain-with-plantuml/examples/gcp.puml) |

To list the libraries and versions inside this JAR, run `plugin/skills/explain-with-plantuml/scripts/plantuml -stdlib` from the checkout.

## Illustrate a document or survey a repository

Give `illustrate-doc` a document and a reader’s question. It checks the answer against its sources and embeds the rendered diagram beside the relevant passage with a text alternative.

> Use illustrate-doc on examples/field-notes/manual.md. When does an editor see the import summary?

For a repository-wide survey, ask for `scan-diagrams`. It returns candidate passages and reader questions.

## Install for your agent

Follow the [getting-started guide](docs/install.md) to install all three skills for Claude Code, Codex, Grok, or Antigravity on Linux, macOS, or Windows with WSL 2. It includes install commands and a first-use prompt for each skill.

## Set up PlantUML

The explanation skill includes PlantUML 1.2026.9 and its standard library. Follow the [renderer setup and first render](docs/install.md#choose-your-renderer-tools) to use the bundled launcher with mise or system packages.

### Use existing tools or system packages

Follow the [system package instructions](docs/install.md#use-java-and-graphviz-from-system-packages) to use Java 17 or newer and Graphviz. For a standalone render on Windows, see [the native PowerShell commands](docs/install.md#render-a-diagram-in-native-powershell).

## Use another agent

Give the agent access to the checkout.

For conversation or standalone diagrams, ask it to follow the [PlantUML explanation instructions](plugin/skills/explain-with-plantuml/SKILL.md). For document edits, use the [illustration instructions](plugin/skills/illustrate-doc/SKILL.md). For a survey, use the [scanning instructions](plugin/skills/scan-diagrams/SKILL.md).

For a manual install, copy the complete `explain-with-plantuml` skill directory, including `scripts/` and `runtime/`. To embed diagrams in documents, copy `illustrate-doc` alongside it. You can copy `scan-diagrams` on its own for surveys.

## Read the illustrated guides

These examples use a fictional Field Notes extension. Each guide gives the facts behind its diagram.

- The [installation example](examples/field-notes/install.md) uses a decision diagram to show how users choose between a catalog and a local folder.
- The [import guide](examples/field-notes/manual.md) uses a sequence diagram to show when an editor sees a saved import summary.

## Run the repository checks

Open a shell with the contributor tools from the agent-practice-diagramming checkout.

```sh
mise -E dev install
mise -E dev exec -- sh
just test
```

The suite renders the conversation diagrams, illustrated guides, architecture examples and four notation examples. It also checks the installation manifests and exercises scratch cleanup.

Use `just test --filter 'scratch cleanup' tests` for one case.

The recipes and tests use POSIX `sh`.

The dev environment adds ShellSpec, Perl 5, jq, xmllint, rsvg-convert, shfmt and ShellCheck. With those tools, you can run `just test` and `just lint`. Add Agent Practice Docs to PATH for `just docs`.

The full check, `just ci` or `just check`, also requires `agent-practice-sprawl`.

Set `BUILD_SCRATCH_ROOT` to an existing writable directory in an ignored `.env.just` to run tests there. Each run holds a lock on its own directory.

`just clean` removes this project’s marked, completed runs on that disk.

With no scratch setting, tests use the ordinary temporary directory and cleanup has nothing to remove.

Scratch uses Perl’s kernel file lock and the BSD/GNU `find -xdev -depth -delete` operation to keep cleanup on the run’s filesystem.

See the [agent instructions](AGENTS.md), [writing style](docs/process/writing-style.md) and [issue guide](docs/issues/README.md) for repository conventions.

## License

The original Agent Practice Diagramming code, skills, and documentation are licensed under the [Apache License 2.0](LICENSE). The standalone plugin includes a [copy of that license](plugin/LICENSE).

The bundled PlantUML JAR is the upstream MIT build. The plugin includes its [license](plugin/skills/explain-with-plantuml/runtime/LICENSE-PlantUML) and [source record](plugin/skills/explain-with-plantuml/runtime/SOURCE).

PlantUML's bundled libraries and icons retain their own terms.
