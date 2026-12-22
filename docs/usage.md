---
kind: guide
status: active
last_verified: 2026-12-01
---

# Use diagrams to answer a question

Each skill turns one reader question into one picture, or into a list of places that need one. Name the skill in your prompt, or describe the question and let the agent pick. This guide gives a prompt you can copy for each skill, what the agent does, which files appear, and how to check the result.

Install the plugin and pass the render check in the [installation guide](install.md) first.

| Skill | Use it when | What you get |
| --- | --- | --- |
| [`explain-with-plantuml`](../plugin/skills/explain-with-plantuml/SKILL.md) | The picture belongs in chat or a handoff | An SVG and its `.puml` source, plus a short text answer |
| [`illustrate-doc`](../plugin/skills/illustrate-doc/SKILL.md) | The picture belongs beside one paragraph of a document | An SVG and `.puml` in a diagrams folder, with the image and alt text added to the document |
| [`scan-diagrams`](../plugin/skills/scan-diagrams/SKILL.md) | You want to know which passages need a picture | A ranked list in chat. It writes no files. |

Good prompts share three things. They state the question the picture must answer. For a claim about current behavior, they point to a place to check it, such as a test, trace, source file or guide. They ask the agent to label proposals and assumptions inside the picture.

## Preview a change in chat

Use `explain-with-plantuml` when you want to see a plan, an option or a failure before anything changes. Copy this prompt.

> Show how my photo folders will look if we copy the originals into an album. Show the proposed result before changing any files.

The agent works in four steps:

1. It picks a diagram kind that fits the question, such as a before-and-after view for a choice or a sequence for a failure.
2. It writes a `.puml` file and renders it with the bundled launcher.
3. It opens the image, follows the arrows and checks that the picture answers the question.
4. It replies with the picture, a one-line answer, and a link to the source.

For a chat answer, the files go in a temporary location, and the reply links to them. For project documentation, they go in the project’s diagram folder.

Check the result in three ways:

- Open the SVG and answer the question from the picture alone.
- Confirm that proposals and guesses are labeled as such inside the picture.
- Open the `.puml` link. It is plain text you can edit.

If the preview is wrong, say what to change and ask for a new preview. In this example, the corrected plan keeps the original and renames the album to Holiday.

![In the revised preview, beach.jpg stays in Downloads and the agent would put a copy in Holiday / July 12.](../examples/agent-conversation/photo-plan.svg)

[Diagram source](../examples/agent-conversation/photo-plan.puml)

### Trace behavior before changing code

Give the agent the change you are considering, the question, and the files that hold the answer.

> Use the scratch scripts and tests to show whether cleanup can remove an active test directory. Point to the condition that prevents it.

![Cleanup skips the directory while any process holds its lock. After the last holder closes the descriptor, a later cleanup can acquire the lock, recheck the directory, and remove it.](../examples/builder-discussion/cleanup-lock.svg)

[Diagram source](../examples/builder-discussion/cleanup-lock.puml)

A trace like this one names its evidence in comments inside the `.puml` file. Open the source and check that each comment points to a real file or test. A background child can inherit the lock descriptor and keep it open after the foreground command returns. Cleanup still skips that directory until the last holder closes the descriptor.

### Show an architecture relationship

> Where does a search request go after it reaches the Kubernetes service?

![In this example the Search service on port 80 routes requests to the Search API pod on port 8080.](../plugin/skills/explain-with-plantuml/examples/kubernetes.svg)

[Diagram source](../plugin/skills/explain-with-plantuml/examples/kubernetes.puml)

The packaged architecture examples show made-up systems and use the bundled standard library. The agent starts from them and replaces the labels and links with ones from your evidence.

| Reader’s question | Library and example |
| --- | --- |
| Who uses the catalog and what does it depend on? | C4 system context, shown in the [diagram guide](../plugin/skills/illustrate-doc/references/diagram-guide.md) |
| Which application implements product search? | [ArchiMate](../plugin/skills/explain-with-plantuml/examples/archimate.puml) |
| Which channel receives an accepted order? | [Enterprise Integration Patterns](../plugin/skills/explain-with-plantuml/examples/messaging.puml) |
| Where does the thumbnail worker write its output? | [AWS](../plugin/skills/explain-with-plantuml/examples/aws.puml), [Azure](../plugin/skills/explain-with-plantuml/examples/azure.puml), [Google Cloud](../plugin/skills/explain-with-plantuml/examples/gcp.puml) |

For a deployment question you may want a map of hosts. For a proposed screen you may want a wireframe. The [diagram guide](../plugin/skills/illustrate-doc/references/diagram-guide.md) helps you choose a view.

## Put a picture beside a passage

Use `illustrate-doc` when a document needs a picture next to a specific paragraph. Give it the document, the passage and the reader’s question.

This practice exercise uses a copy of the fictional Field Notes manual with its picture removed. From the checkout root, make the copy inside the ignored `.scratch` folder. The command prints the path to give the agent.

```sh
mkdir -p .scratch
practice=$(mktemp -d .scratch/field-notes-practice.XXXXXXXX)
sed '/^!\[/,$d' examples/field-notes/manual.md > "$practice/manual.md"
printf '%s/manual.md\n' "$practice"
```

Copy this prompt and paste in the printed path.

> Use illustrate-doc on the manual at [paste the printed path]. When does the editor show the saved import summary? Add one diagram beside the paragraph that answers the question and link its editable source.

The agent works in five steps:

1. It writes the answer in one sentence and picks a diagram kind. Here that is a sequence, because the question is about the order of events.
2. It checks every arrow and condition against the document and records the evidence in comments in the source.
3. It renders the source with the bundled launcher.
4. It opens the image at reading width and checks labels, arrows and clipping.
5. It adds the image, alt text and a source link right after the paragraph.

Afterwards the practice folder holds the edited `manual.md` and a diagrams folder near it, such as `diagrams/import-summary.puml` and `diagrams/import-summary.svg`. The agent may choose a different file name. If the project already has a diagram folder, the agent uses that.

Check the result:

1. Open the practice manual and follow its new relative links to the SVG and the `.puml` source.
2. Hide the image and read only the alt text. It should say that the worker saves both counts when the import ends, and that the editor shows them the next time you open the same notebook.
3. Compare your result with the finished [import guide](../examples/field-notes/manual.md). The [installation guide](../examples/field-notes/install.md) shows the same skill with a decision flow.

If rendering fails, the agent leaves the paragraph as text, keeps the draft source out of the document and reports the failed command. Delete the practice folder when you are done.

## Find the next passage to illustrate

Use `scan-diagrams` to survey a repository or one folder. Copy this prompt.

> Scan this repository’s onboarding docs. Find up to three places where readers have to infer the order of steps or a handoff. Give the file, section, reader question, and evidence for each.

The agent reads the README and the relevant docs. It follows references into code, config and tests, and checks which existing images already answer a question. It writes no files.

The reply is a short ranked list. Each entry gives the document and heading, a reader question, a diagram kind, the source files that support it, and what the picture would make easier. If no passage would gain from a picture, the agent says so.

Check that each entry names a real heading and that its evidence points to real files. To act on one, pass its document and question to `illustrate-doc`.

## Render or edit a diagram yourself

Every picture comes with a `.puml` source you can edit and render again. From the checkout root, render a file with the bundled launcher. The SVG appears next to the source.

```sh
plugin/skills/explain-with-plantuml/scripts/plantuml -failfast2 -tsvg path/to/diagram.puml
```

The launcher works from any folder, and relative paths are read from your current folder. To list the bundled libraries and their versions, run `plugin/skills/explain-with-plantuml/scripts/plantuml -stdlib`. To show the PlantUML, Java and Graphviz versions, run the launcher with `-version`. The bundled PlantUML is version 1.2026.9.

## Hand a design question to the diagramming skill

When you use Agent Practice Architecture, give it the design question and the evidence for the current proposal. With this plugin installed, the design skill can pass that material to `explain-with-plantuml` and bring the picture back into the review. If the picture belongs beside a paragraph of the design doc, use `illustrate-doc` for that passage. [Agent Practice Architecture drawing guidance](https://github.com/sengine-team/agent-practice-architecture/blob/main/plugin/skills/design-a-user-flow/references/drawing-designs.md)

For a worked handoff, follow [the interrupted-import diagram](../plugin/skills/explain-with-plantuml/examples/resume-import.svg) from relaunch through the check on the saved file.

## Use the skills directly

You can use the skills with an agent that has no plugin system. Each skill is a folder with a `SKILL.md` file that tells the agent what to do.

1. Copy the skill folders you need into the folder your agent reads skills from. If it has none, give it access to the checkout and ask it to follow the `SKILL.md` you want.
2. Copy all of `explain-with-plantuml`, including its `scripts/` and `runtime/` folders. It holds the launcher and the PlantUML JAR.
3. Copy `illustrate-doc` into the same parent folder as `explain-with-plantuml`. It finds the launcher at `../explain-with-plantuml/scripts/plantuml`.
4. Copy `scan-diagrams` on its own if you only need surveys. It renders nothing.

Check the copy by running the launcher from its new place. Replace `<skills folder>` with the folder you copied into.

```sh
"<skills folder>/explain-with-plantuml/scripts/setup-plantuml" --check-bundled
```

It should print `Verified C4 rendering with` and the launcher path. The copy follows the same renderer rules as the plugin. With mise, the copied runtime config needs no `mise trust`, because it only pins tools. See [choose your renderer tools](install.md#choose-your-renderer-tools).

## Use it with the other Agent Practices tools

Agent Practice Diagramming runs on its own. When you use the tools together, each has its own role.

| Tool | Where it fits |
| --- | --- |
| [Agent Practice Architecture](https://github.com/sengine-team/agent-practice-architecture) | During design, it can hand the diagramming skill a reader question, the current proposal, and supporting evidence. The picture goes back into the design discussion. |
| [Agent Practice Builds](https://github.com/sengine-team/agent-practice-builds) | Its conventions put render, test, and cleanup commands behind shared `just` recipes. This checkout uses them for its contributor checks. |
| [Agent Practice Docs](https://github.com/sengine-team/agent-practice-docs) | When a diagram goes into a project guide, it can index the page and check its links. This checkout runs that check with `just docs`. |
| [Agent Practice Sprawl](https://github.com/sengine-team/agent-practice-sprawl) | It reports source growth and boundary findings against a repo’s budgets. This checkout runs it in the contributor gate. |
| [Agent Practice Writing Code](https://github.com/sengine-team/agent-practice-writing-code) | It offers language skills and optional hooks for code changes, including POSIX shell checks for launchers like ours. |
