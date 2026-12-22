---
kind: architecture
status: active
last_verified: 2026-12-15
---

# How Agent Practice Diagramming fits together

Agent Practice Diagramming is one plugin folder that four agent hosts can load. Inside it, three skills decide what to draw, and one shell launcher turns PlantUML source into SVG with the bundled JAR. Java and Graphviz come from mise or from the system. The rest of the checkout installs, checks, tests or documents the plugin.

The pictures below use [C4](https://c4model.com/) for structure and PlantUML activity diagrams for the flows. C4 draws a system at fixed zoom levels: its context first, then the parts inside it. Each picture links to its `.puml` source, and comments in the source name the files and recipes behind each box and arrow.

## Agent Index

- **Kind:** architecture
- **Status:** active
- **Read when:** changing the launcher, `setup-plantuml`, the installer, the manifests or the test gate, or explaining how the parts connect.
- **Search terms:** architecture, C4 context, components, install flow, render flow, setup-plantuml, mise, Graphviz, SHA-256, runtime notices, just ci.

## Who uses the plugin and what it needs

A person asks an agent host a question, and the host runs a skill from this plugin. The supported hosts are Claude Code, Codex, Grok and Antigravity. To draw, the plugin needs a Java runtime and Graphviz `dot`. mise is optional. When it is on PATH, the launcher asks it for pinned versions: OpenJDK 21.0.13.1 and Graphviz 14.1.2, set in [`runtime/mise.toml`](../../plugin/skills/explain-with-plantuml/runtime/mise.toml).

![C4 context view. A person asks an agent host a question and installs the plugin with install.sh. The installer registers the plugin through the host's plugin CLI. The host loads the skills and runs the launcher. The plugin looks up java and dot through mise, which installs both, and starts plantuml.jar on Java. Java calls Graphviz dot through GRAPHVIZ_DOT.](../diagrams/system-context.svg)

[Diagram source](../diagrams/system-context.puml)

## What a host loads from the checkout

The installer and two marketplace catalogs sit at the checkout root. Everything a host loads lives under `plugin/`. Claude Code and Codex read a catalog, and both catalogs point at `./plugin`. Grok and Antigravity install `plugin/` directly. Each host has its own manifest in `plugin/`: [`.claude-plugin`](../../plugin/.claude-plugin/plugin.json), [`.codex-plugin`](../../plugin/.codex-plugin/plugin.json) and [`.antigravity-plugin`](../../plugin/.antigravity-plugin/plugin.json).

The three skills are plain `SKILL.md` files.

- [`explain-with-plantuml`](../../plugin/skills/explain-with-plantuml/SKILL.md) draws a picture that answers one question in chat or a handoff.
- [`illustrate-doc`](../../plugin/skills/illustrate-doc/SKILL.md) puts a checked picture beside a document passage.
- [`scan-diagrams`](../../plugin/skills/scan-diagrams/SKILL.md) ranks passages that need a picture. It renders nothing and hands its choice to `illustrate-doc`.

The first two skills render with [`scripts/plantuml`](../../plugin/skills/explain-with-plantuml/scripts/plantuml). [`scripts/setup-plantuml`](../../plugin/skills/explain-with-plantuml/scripts/setup-plantuml) checks a renderer or installs a standalone `plantuml` command. Both read from `runtime/`, which holds `plantuml.jar`, `mise.toml`, the license notices and the [`SOURCE`](../../plugin/skills/explain-with-plantuml/runtime/SOURCE) record.

![C4 component view of the checkout. The person runs install.sh, which stages a copy and then registers it with the agent host. Claude Code and Codex read the marketplace catalogs, which point at plugin/. The host loads the skills. The skills render with scripts/plantuml, which runs plantuml.jar and reads mise.toml in runtime/. scripts/setup-plantuml probes the launcher with --check-bundled and copies the JAR and notices from runtime/.](../diagrams/containers.svg)

[Diagram source](../diagrams/containers.puml)

## Install on a host

`sh install.sh` copies this checkout to a shared directory and registers the hosts you select. With no flags it uses each of `claude`, `codex`, `grok` and `agy` that is on PATH. `--host all` requires all four and exits 1 before copying if one is missing. `--host none` only copies. `--dry-run` prints the plan and writes nothing. A failed Claude plugin update falls back to a user-scoped install. An unrecovered host failure exits 1. If `codex plugin marketplace add` fails, the installer stops before `codex plugin add`. The public entry is [`install.sh`](../../install.sh). Each host sequence is in [`scripts/install/`](../../scripts/install/), and [`tests/test_install.sh`](../../tests/test_install.sh) checks them with stub hosts.

![Activity diagram of install.sh. Invalid flags print usage and exit 2. A missing required host, or no host at all in the default mode, exits 1 before any copy. A dry run prints the plan and exits 0. Uninstall removes this plugin from the selected hosts, and also removes the shared copy when the selection is every host, all four hosts, or none. Otherwise the installer copies the checkout to the shared current directory. If Antigravity is selected, strict validation runs first and a failure exits 1. For each selected host, Claude points its marketplace at that copy and installs or updates the plugin. Codex adds the marketplace when the root differs and exits 1 before adding the plugin if that add fails. Grok uninstalls every matching entry, then installs the staged plugin with --trust. Antigravity installs the staged plugin. The installer then exits 0.](../diagrams/install-flow.svg)

[Diagram source](../diagrams/install-flow.puml)

## Render a diagram from a skill

The launcher picks `java` and `dot`, then runs the bundled JAR on the caller's arguments. It uses mise when mise is on PATH, unless `AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS=1` is set. With mise, it looks up both tools in the `runtime/` folder and installs them if either is missing. Without mise, it takes `java` and `dot` from PATH and stops with a message if either is missing. Either way, it sets `GRAPHVIZ_DOT` and runs Java headless.

The launcher keeps the caller's working directory, so relative `.puml` paths work. By default, PlantUML writes the SVG beside its source. The logic is in [`scripts/plantuml`](../../plugin/skills/explain-with-plantuml/scripts/plantuml). [`tests/check-runtime.sh`](../../tests/check-runtime.sh) covers the mise path, the opt-out and a machine without mise.

![Activity diagram of the launcher. It is run from the caller's directory. If mise is on PATH and system tools are not requested, it asks mise in runtime/ for conda:openjdk java and conda:graphviz dot, and runs mise install for both if either is missing. Otherwise it needs java and dot on PATH, or it prints how to get them and stops. It then sets GRAPHVIZ_DOT, runs java headless with runtime/plantuml.jar, and PlantUML writes diagram.svg beside diagram.puml.](../diagrams/render-flow.svg)

[Diagram source](../diagrams/render-flow.puml)

## Check or install a standalone plantuml

`setup-plantuml` has three modes, and only the mode without a flag installs a `plantuml` command.

- `--check-bundled` renders a C4 probe with the skill's own launcher. It uses whichever tools the launcher picks, mise or system. It writes nothing under the install prefix, though the launcher may have mise install its pinned tools.
- `--check` passes only if a `plantuml` already on PATH renders the probe.
- With no flag, it reuses a working `plantuml` on PATH or under the install prefix. Otherwise it installs one.

The install path uses system `java` and `dot`, not mise. The prefix is `PLANTUML_PREFIX`, which defaults to `$HOME/.local` and must be absolute. The JAR goes to `share/agent-practice-diagramming/plantuml-mit-1.2026.9.jar` under the prefix, beside copies of the notices. A small launcher goes to `bin/plantuml`. Each step is checked with the probe before the script reports success. The `case` block at the top of [`setup-plantuml`](../../plugin/skills/explain-with-plantuml/scripts/setup-plantuml) parses the mode.

![Activity diagram of setup-plantuml. With --check-bundled it renders the C4 probe with scripts/plantuml and stops. Otherwise it fails if dot is not on PATH. If plantuml on PATH renders the probe, it reports verified, and when run without --check on the managed launcher it first verifies the JAR's SHA-256 and restores missing notices. With --check and no working plantuml, it fails. If prefix/bin/plantuml exists, it reports verified when that command renders the probe, repairing notices if managed, and fails otherwise. Otherwise it checks java -version, copies the JAR into prefix/share/agent-practice-diagramming unless already there, verifies its SHA-256, copies the notices, probes the JAR with system java, writes prefix/bin/plantuml, probes it and reports verified.](../diagrams/setup-flow.svg)

[Diagram source](../diagrams/setup-flow.puml)

## Where state lives

The checkout holds no runtime state of its own. Each piece of state below belongs to one part.

- **The checkout.** Git tracks `plugin/`, including the 17.9 MB `runtime/plantuml.jar`. It also tracks the Agent Practice Sprawl baseline in `.agent-practice-sprawl/baseline.json`.
- **Agent hosts.** Each host CLI records the installed plugin in its own place. This repo does not read or write that record.
- **mise.** mise keeps the pinned Java and Graphviz in its own install directory. It must trust `runtime/mise.toml` before the launcher can use it. The [install guide](../install.md#use-mise) shows the trust step.
- **The setup prefix.** `setup-plantuml` writes `bin/plantuml` and `share/agent-practice-diagramming/` under `PLANTUML_PREFIX`. It works in a temporary directory that it removes on exit.
- **Rendered diagrams.** PlantUML writes each SVG beside its `.puml`, or to the folder given with `-o`.
- **Test scratch.** With `BUILD_SCRATCH_ROOT` set in the ignored `.env.just`, each test run gets its own `agent-practice-diagramming.*` folder there. The folder is locked while the run is active. `just clean` removes finished runs.
- **Ignored local folders.** `.scratch/`, `writing-sessions/` and the `.agent-practice-docs/` index are listed in `.gitignore`.

## What is checked before a renderer is trusted

Every `setup-plantuml` mode runs a render probe. The SHA-256 and notice checks run only when the script installs its own copy or repairs the launcher it wrote. A `plantuml` on PATH that the script did not install passes on the probe alone. The bundled launcher runs none of these checks when it renders.

1. **The JAR's SHA-256.** The script pins version 1.2026.9 and its hash in its `version` and `sha256` variables. The same hash is in `runtime/SOURCE`. It checks the copy before and after installing it. It also checks an existing managed JAR when it repairs notices.
2. **The notices.** It copies every `LICENSE-*`, `NOTICE-*` and `SOURCE` file from `runtime/` next to the installed JAR. It fails if `LICENSE-PlantUML` is missing or empty. A rerun without `--check` restores any missing notice, but only for the launcher it wrote itself. [`tests/check-setup.sh`](../../tests/check-setup.sh) deletes notices and checks that they come back.
3. **A real render.** Every mode, including `--check` and `--check-bundled`, renders a small C4 diagram and looks for the `Renders` label in the SVG. This proves that Java, Graphviz and the bundled C4 library all work.

The launcher trusts the committed JAR and does not hash it. Git history is what protects that file.

## The check gate: just ci

`just ci` is the full local gate. Just 1.59.0, pinned in [`mise.toml`](../../mise.toml), runs the private recipe `_wait-cpu` once and then `just check`. `_wait-cpu` runs `wait-for-cpu` when that command is on PATH, and it does nothing when the command is missing. `just test` and `just check` depend on the same recipe. `just lint` does not. `just --dry-run ci` shows the single wait before the six recipes below.

[`.github/workflows/ci.yml`](../../.github/workflows/ci.yml) runs a narrower read-only check on pull request and workflow dispatch for Ubuntu, macOS, and Windows. It does not run `just ci`. Ubuntu and macOS run `just lint`. When `agy` is on PATH they then run `just test`. Without `agy` they run the ShellSpec examples whose names match `renders`, `resolves`, `verifies`, `runtime notices`, `uses mise`, or `scratch`, then `install.sh --help` and `install.sh --dry-run --host none`. That dry run must print `dry-run: stage`. macOS installs Homebrew `flock` first, because the runner has no `flock`. Windows syntax-checks `install.sh` and `scripts/install/*.sh`, then runs the same help and dry-run smoke. The [contributor guide](../contributing.md) lists the local tools.

1. **`just format-check-config`** checks justfile and TOML formatting.
2. **`just lint`** runs `shfmt -ln posix` and `shellcheck -s sh` on the installer, scripts, launcher and tests.
3. **`just lint-config`** lints Markdown, TOML and YAML.
4. **`just test`** runs ShellSpec through [`scripts/with-build-scratch`](../../scripts/with-build-scratch). [`tests/agent-practice-diagramming_spec.sh`](../../tests/agent-practice-diagramming_spec.sh) has nine examples. They cover renders, manifests, install, setup, runtime selection and scratch cleanup. [`tests/diagram-check_spec.sh`](../../tests/diagram-check_spec.sh) has eight examples for `diagram-check`: remote includes, local and stdlib includes, source comments, exact PlantUML error lines, SVG inspection, Markdown alt text and links, stale SVGs, and the shipped diagrams.
5. **`just docs`** runs `agent-practice-docs check --strict` on the indexed Markdown.
6. **`just agent-practice-sprawl`** checks growth against the committed baseline without updating it. [`agent-practice-sprawl.toml`](../../agent-practice-sprawl.toml) sets enforce mode. The `diagram-check` module is budgeted at 723 lines. ap:ovr approved that budget on 2026-12-12. The module path is `plugin/skills/explain-with-plantuml/scripts/diagram-check`. Its tests are `tests/diagram-check_spec.sh` and `tests/check-diagram-check.sh`. It validates PlantUML sources, renders and inspects SVGs, checks Markdown links and alt text, and detects stale SVGs.

The render test re-renders every linked image in the README, the usage guide, this page and the Field Notes examples with the bundled launcher. It fails when a fresh render's text labels differ from the committed SVG, so edit a `.puml` here and re-render its SVG in the same change.

![C4 view of just ci. The maintainer runs just ci. The gate runs wait-for-cpu once when that command is installed, then just check. The gate checks configuration formatting, lints shell and configuration files, starts ShellSpec through the scratch runner, checks the docs index in strict mode, and checks growth in enforce mode without updating the baseline. ShellSpec also tests the scratch cleaner.](../diagrams/check-gate.svg)

[Diagram source](../diagrams/check-gate.puml)
