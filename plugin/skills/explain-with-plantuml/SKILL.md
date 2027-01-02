---
name: explain-with-plantuml
description: Use when someone wants a PlantUML explanation, decision preview, failure trace, or standalone diagram, or when a planner or Agent Practice Architecture asks for a picture that answers a specific question. Not for scanning a whole repo for candidates (use scan-diagrams) or embedding into a specific doc passage (use illustrate-doc).
---

# Explain with PlantUML

Start with what the person needs to understand, decide, or do next. A question in chat, a change under review, a trace, or a sketch is enough. When a paragraph makes the reader keep track of several actors, branches, or options, draw the relationship where you would otherwise explain it in prose. The person need not ask for a diagram by name.

When a planner or Agent Practice Architecture calls this skill, use its reader question, supporting facts or proposal, and the artifact it wants back. Honor its choice of diagram kind and whether the visual is optional or required. Ask one focused question if a missing detail blocks the answer. Stay within this question and its evidence. The caller owns the survey, design, and next decision.

| Question | What to draw |
| --- | --- |
| What do you think I asked for? | Sketch the starting point and proposed result using the person's own terms. Mark the assumption they can correct. |
| What would each option mean for me? | Show the same concrete example after each choice. Label what stays, moves, appears, or disappears. |
| What belongs here, and what runs elsewhere? | A C4 context or container view. Mark the boundary and name what crosses it. |
| Where does this value come from? | A data flow with the producer, transformation, store and consumer. Label arrows with the data. |
| Which call happens first? Why did this run fail? | A sequence from one trace. Show the first unexpected event. Include a reply only when one exists. |
| Which path runs? What happens on retry? | An activity diagram with the actual guards, or a state diagram for one object's lifetime. |
| Where would this run after rollout? | A deployment view naming the processes and hosts that change. |
| How would a builder use the proposed tool? | A [Salt wireframe](references/salt-wireframes.md) with the controls, command or output needed for one task. |
| Which design should we build? | Comparable views of the same scenario. Label the changed relationship, its consequence, and the decision still open. |
| What can the next builder start now? | A dependency diagram with deliverables on nodes, prerequisites on arrows, and the next unblocked task. Use a timeline when dates matter. |

Use the names the person recognizes. For a builder, use labels they can find in the code, CLI, issue or design brief. Keep one question per picture. Trace claims about current behavior to named sources and record them in PlantUML comments. Label a proposal, hypothesis, or example as such **inside the picture**. For a diagnosis, distinguish what the trace shows from a cause still being tested. For a design choice, use the same inputs and terms in each option.

For cloud, vendor-icon, enterprise architecture and messaging diagrams, start with the [packaged examples](examples/). For a generic host and process layout, use the deployment form in [notation](references/notation.md). Replace example entities and connections with ones supported by the caller’s evidence.

Render and validate with [diagram-check](scripts/diagram-check), which invokes the [bundled PlantUML launcher](scripts/plantuml). Set `skill_dir` to the absolute directory containing this SKILL.md and run from the caller’s working directory. With mise available, first use can download the pinned Java and Graphviz runtimes. If downloads are restricted, provision them before rendering.

For a chat answer, use a temporary artifact the person can open. For project documentation, keep the source and image together in the project’s diagram directory. Write an editable `.puml` with local or bundled includes and source comments, then run `"$skill_dir/scripts/diagram-check" --write cleanup.puml`. The command blocks remote `!include` URLs. It verifies local and stdlib includes and source comments. It runs one PlantUML pass and prints each `Error line N`. It inspects the SVG for unexpanded macros and for an aspect ratio above 4, then writes the verified SVG. Use `--check-stale` to compare a fresh render with the committed SVG. It fails when that SVG is missing, when the committed file has a `plantuml-src` marker that differs from the fresh render, or when the text labels differ. When the committed SVG has no `plantuml-src` marker and a sibling `render-versions.txt` matches this machine, it also fails if the bytes differ after every `<?plantuml ... ?>` instruction is removed. Identical bytes pass. `--max-aspect` changes the ratio limit. `--min-alt` changes the minimum alt-text length. The default is 20 characters after leading and trailing whitespace is removed. An empty alt fails. So does an alt whose whole trimmed text equals one of these words in any case: diagram, image, chart, figure, architecture, flow, svg, todo, or tbd. `--no-render` returns after the include and comment checks and does not run PlantUML. `--allow-no-comments` accepts a source with no comments. `--plantuml CMD` selects the launcher. With no path, a directory named `docs/diagrams` is checked when it exists. Otherwise the command exits 2. Check the exit status and open the image from this run at the width the reader will see. Follow the arrows, read the labels, and answer the original question from the picture. Repair and render again if a reader would have to guess; [render fixes](references/render-fixes.md) lists the layout changes for each problem.

If an optional visual cannot be rendered or inspected, answer the question in text so the caller can continue. If a required image cannot be rendered or inspected, report the failed command or unavailable check and mark delivery incomplete. An explicit request to render makes the image required. Link any editable source as a draft. A pre-existing image cannot verify the current render. Run `"$skill_dir/scripts/setup-plantuml" --check-bundled` to render a C4 probe with the skill’s launcher. Use `"$skill_dir/scripts/plantuml" -testdot` to check its Graphviz connection. Run setup without `--check` only when installation is authorized.

In chat, show the picture in the reply when supported. Otherwise link the image directly. Give a short text alternative stating the answer, link the editable source, and name the decision or next check when one remains. For a handoff, return the answer, source and image paths when available, and render and inspection status to the caller so it can resume. In a conversation about intent, point to the uncertain part and ask one concrete question, such as “Should the original photo stay in Downloads?” A reply can change a label, branch, or outcome. Redraw the affected part and show the revised result. If the person asked for a preview, stop there so they can check it.

For a lasting guide or handoff, put the same material where the reader will look for it. An existing document is optional. Use `illustrate-doc` directly when the caller wants an image embedded beside a named passage.

## References

- [Notation](references/notation.md) for data flow, deployment and dependency pictures. The [diagram guide](../illustrate-doc/references/diagram-guide.md) covers C4, sequence, activity and state.
- [Salt wireframes](references/salt-wireframes.md) and the [Salt recipes](examples/salt-patterns/README.md) for screens and controls.
- [Render fixes](references/render-fixes.md) for a picture that is too wide, crowded or overlapping, or a render that fails.
- [Worked examples](references/worked-examples.md): revising a preview after the person chooses, and tracing a recovery across sessions.
