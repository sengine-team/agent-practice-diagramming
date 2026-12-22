---
name: verify-app
description: Use to verify the three diagramming prompts against a disposable Field Notes guide, and the installer contract against stub hosts.
---

# Verify diagramming prompts

Drive the checkout skills in the current agent session. One Field Notes fixture supplies the facts for all three prompts.

## Doctor

From the checkout root, check the local renderer, SVG tools and feature template. A Docs CLI that accepts the dry run supports feature scaffolding.

```sh
command -v java && command -v dot && command -v xmllint && command -v rsvg-convert
agent-practice-docs new feature probe --status draft --dry-run
export AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS=1
launcher="$PWD/plugin/skills/explain-with-plantuml/scripts/plantuml"
"$launcher" -testdot
```

## Launch

Run these commands in the same shell. Keep the install illustration. It gives the scan an example of a question already answered.

```sh
repo=$(pwd -P)
mkdir -p "$repo/.scratch"
run=$(mktemp -d "$repo/.scratch/field-notes.XXXXXXXX")
proof=$(mktemp -d "$repo/.scratch/evidence.XXXXXXXX")
mkdir -p "$run/chat" "$run/guide/diagrams"
printf '# Field Notes\n\nRead manual.md for import counts and install.md for setup.\n' > "$run/guide/README.md"
sed '/^!\[/,$d' examples/field-notes/manual.md > "$run/guide/manual.md"
cp examples/field-notes/install.md "$run/guide/"
cp examples/field-notes/diagrams/install-routes.* "$run/guide/diagrams/"
(cd "$run/guide" && find . -type f -exec sha256sum {} + | sort) > "$proof/before"
```

## Drive

Follow each checkout skill listed in the map. Give it the prompt under **Driving it** in the corresponding feature page. Then substitute the absolute scratch paths for the guide, manual and chat directory.

Run `feat.rank` first. Save the reply outside the guide. Before either drawing prompt, compare the guide with its original inventory.

```sh
(cd "$run/guide" && find . -type f -exec sha256sum {} + | sort) > "$proof/after-scan"
diff -u "$proof/before" "$proof/after-scan"
```

Run `feat.draw` using the manual as evidence and the chat directory for output. Follow the links in the reply.

Run `feat.embed` against the scratch manual. Resolve both links relative to the manual and read the passage with the image hidden.

Run `feat.install` from the checkout root. It does not use the Field Notes guide.

```sh
mise -E dev exec -- sh tests/test_install.sh
```

The command requires Antigravity on PATH. Stub hosts record registration commands in a temporary directory. The real Antigravity CLI validates the staged manifest. A failing line names the contract that broke: the replaced paths, the idempotent rerun, automatic host selection, a missing host, `--host none`, the dry run, uninstall scope, bad flags, the deprecated positional host, or a Codex marketplace add that must stop before `codex plugin add`.

## Evidence

For each drawing prompt, save its render exit status, source, SVG and preview under its own name in the proof directory. Use the returned source path as `source` and its sub-feature ID as `id`. Run the checks on a fresh output from this exercise.

```sh
xmllint --noout "${source%.puml}.svg"
cp "$source" "$proof/$id.puml"
cp "${source%.puml}.svg" "$proof/$id.svg"
rsvg-convert -b white -w 540 -o "$proof/$id.png" "$proof/$id.svg"
```

Open each preview. Follow the arrows through the save, reopen and sidebar display. Record each ID, prompt, reply and verdict in `$proof/results.md`. Record **Pass** when every expected observation for that prompt matches. Record **Fail** with the observed mismatch, or **Unrun** with the missing prerequisite. A successful render alone cannot verify the passage placement or the scan.

## Cleanup

After saving the results, remove only this run’s fixture. The evidence directory is its sibling.

```sh
test -s "$proof/results.md" && rm -r -- "${run:?}"
test -s "$proof/results.md"
```

## Helpers

The bundled launcher renders editable sources with `"$launcher" -failfast2 -tsvg "$source"`. System tools mode uses Java and Graphviz from PATH without installing a runtime.

## Feature-to-Source Map

| Feature | Source paths relative to checkout |
| --- | --- |
| [Draw a standalone diagram](../../../docs/features/draw-diagram.md) | `plugin/skills/explain-with-plantuml/SKILL.md`, `plugin/skills/explain-with-plantuml/scripts/plantuml`, `plugin/skills/explain-with-plantuml/runtime/`, `plugin/skills/explain-with-plantuml/references/` |
| [Illustrate a passage](../../../docs/features/illustrate-passage.md) | `plugin/skills/illustrate-doc/SKILL.md`, `plugin/skills/illustrate-doc/references/diagram-guide.md`, `plugin/skills/explain-with-plantuml/scripts/plantuml`, `plugin/skills/explain-with-plantuml/runtime/`, `plugin/skills/explain-with-plantuml/references/render-fixes.md` |
| [Scan for candidates](../../../docs/features/scan-candidates.md) | `plugin/skills/scan-diagrams/SKILL.md` |
| [Install the plugin from one script](../../../docs/features/install-plugin.md) | `install.sh`, `scripts/install/`, `tests/test_install.sh` |
