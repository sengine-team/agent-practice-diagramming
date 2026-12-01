---
kind: guide
status: active
last_verified: 2026-11-30
---

# Use diagrams to answer a question

Start with what someone needs to understand, decide, or do. Ask for one picture that answers that question. For a claim about current behavior, give the agent a place to check it, such as a test, trace, source file, or guide. Ask it to label proposals and assumptions inside the picture so the reader can tell them apart from observed behavior.

## Preview a change in chat

Use [`explain-with-plantuml`](../plugin/skills/explain-with-plantuml/SKILL.md) when the picture belongs in the conversation or a handoff.

> Show how my photo folders will look if we copy the originals into an album. Show the proposed result before changing any files.

If the proposal uses the wrong folder name or moves something that should stay put, correct it and ask for a new preview. In this example, the corrected plan keeps the original and changes the album name to Holiday.

![In the revised preview, beach.jpg stays in Downloads and the agent would put a copy in Holiday / July 12.](../examples/agent-conversation/photo-plan.svg)

[Diagram source](../examples/agent-conversation/photo-plan.puml)

## Trace behavior before changing code

Give the agent the change you are considering and the question the picture should answer.

> Use the scratch scripts and tests to show whether cleanup can remove an active test directory. Point to the condition that prevents it.

![Cleanup skips the directory while any process holds its lock. After the last holder closes the descriptor, a later cleanup can acquire the lock, recheck the directory, and remove it.](../examples/builder-discussion/cleanup-lock.svg)

[Diagram source](../examples/builder-discussion/cleanup-lock.puml)

A background child can inherit the lock descriptor and keep it open after the foreground command returns. Cleanup still skips that directory until the last holder closes the descriptor. A deployment question may need a map of hosts, while a proposed screen may need a wireframe. Use the [diagram guide](../plugin/skills/illustrate-doc/references/diagram-guide.md) to choose a view.

## Show an architecture relationship

> Where does a search request go after it reaches the Kubernetes service?

![In this example the Search service on port 80 routes requests to the Search API pod on port 8080.](../plugin/skills/explain-with-plantuml/examples/kubernetes.svg)

[Diagram source](../plugin/skills/explain-with-plantuml/examples/kubernetes.puml)

The packaged architecture examples show hypothetical systems and use the local standard library. Change the labels and relationships to match the system you are explaining.

| Reader's question | Library and example |
| --- | --- |
| Who uses the catalog and what does it depend on? | [C4 system context](../plugin/skills/illustrate-doc/references/diagram-guide.md) |
| Which application implements product search? | [ArchiMate](../plugin/skills/explain-with-plantuml/examples/archimate.puml) |
| Which channel receives an accepted order? | [Enterprise Integration Patterns](../plugin/skills/explain-with-plantuml/examples/messaging.puml) |
| Where does the thumbnail worker write its output? | [AWS](../plugin/skills/explain-with-plantuml/examples/aws.puml), [Azure](../plugin/skills/explain-with-plantuml/examples/azure.puml), [Google Cloud](../plugin/skills/explain-with-plantuml/examples/gcp.puml) |

Run `plugin/skills/explain-with-plantuml/scripts/plantuml -stdlib` from the checkout to list the libraries and versions in the bundled JAR.

## Hand a design question to the diagramming skill

When you use Agent Practice Architecture, give it the design question and the evidence behind the current proposal. With Agent Practice Diagramming installed, the design skill can pass that material to `explain-with-plantuml` and bring the picture back into the review. If the picture belongs beside a paragraph in the design doc, use `illustrate-doc` for that passage. [Agent Practice Architecture drawing guidance](https://github.com/sengine-team/agent-practice-architecture/blob/main/plugin/skills/design-a-user-flow/references/drawing-designs.md)

For a worked handoff, follow [the interrupted-import diagram](../plugin/skills/explain-with-plantuml/examples/resume-import.svg) from relaunch through the check on the saved file.

## Put a picture beside a passage

Give [`illustrate-doc`](../plugin/skills/illustrate-doc/SKILL.md) the document, the passage, and a reader's question. It checks the evidence, writes and renders the source, then places the image and alt text beside the passage it explains.

From the checkout root, make a fresh practice copy containing only the title and two paragraphs. The command prints the path to give the agent.

```sh
practice=$(mktemp -d ./field-notes-practice.XXXXXXXX)
sed '/^!\[/,$d' examples/field-notes/manual.md > "$practice/manual.md"
printf '%s/manual.md\n' "$practice"
```

> Use illustrate-doc on the manual at [paste the printed path]. When does the editor show the saved import summary? Add one diagram beside the paragraph that answers the question and link its editable source.

Open the practice manual. Follow its new relative links to the SVG and PlantUML source. Hide the image and read its alt text. It should tell you that the worker saves both counts at import completion and that the editor shows them when you next open the same notebook.

The fictional Field Notes extension has two worked guides. The [installation guide](../examples/field-notes/install.md) shows a decision flow. The [import guide](../examples/field-notes/manual.md) shows a sequence.

## Find the next passage to illustrate

Ask [`scan-diagrams`](../plugin/skills/scan-diagrams/SKILL.md) to read a repo or a subtree. It returns ranked candidates with file locations, reader questions, diagram types, and supporting evidence. Pick a candidate and give it to `illustrate-doc`.

> Scan this repository's onboarding docs. Find up to three places where readers have to infer the order of steps or a handoff. Give the file, section, reader question, and evidence for each.

## Use the skills directly

For an agent without a plugin install route, give it access to the checkout and link the skill you want it to follow. For a manual copy, keep the complete `explain-with-plantuml` skill directory, including `scripts/` and `runtime/`. Copy `illustrate-doc` next to it to embed images in docs. Copy `scan-diagrams` on its own if you only need a survey.

The explanation skill includes PlantUML 1.2026.9 and its standard library. See [renderer setup and the render check](install.md#choose-your-renderer-tools) for mise, system packages, and native PowerShell rendering.
