---
name: explain-with-plantuml
description: Use PlantUML to help people and agents understand each other in conversation, or create standalone visual documentation. Use when a person wants to see what the agent understood, compare choices, explain a design, trace a failure, or hand work to another builder.
---

# Explain with PlantUML

Start with what the person needs to understand, decide, or do next. A question in chat, a change under review, a trace, or a sketch is enough. When a paragraph makes the reader keep track of several actors, branches, or options, draw the relationship where you would otherwise explain it in prose. The person need not ask for a diagram by name.

| Question | What to draw |
| --- | --- |
| What do you think I asked for? | Sketch the starting point and proposed result using the person's own terms. Mark the assumption they can correct. |
| What would each option mean for me? | Show the same concrete example after each choice. Label what stays, moves, appears, or disappears. |
| What belongs here, and what runs elsewhere? | A C4 context or container view. Mark the boundary and name what crosses it. |
| Where does this value come from? | A data flow with the producer, transformation, store and consumer. Label arrows with the data. |
| Which call happens first? Why did this run fail? | A sequence from one trace. Show the first unexpected event. Include a reply only when one exists. |
| Which path runs? What happens on retry? | An activity diagram with the actual guards, or a state diagram for one object's lifetime. |
| Where would this run after rollout? | A deployment view naming the processes and hosts that change. |
| How would a builder use the proposed tool? | A Salt wireframe with the controls, command or output needed for one task. |
| Which design should we build? | Comparable views of the same scenario. Label the changed relationship, its consequence, and the decision still open. |
| What can the next builder start now? | A dependency diagram with deliverables on nodes, prerequisites on arrows, and the next unblocked task. Use a timeline when dates matter. |

Use the names the person recognizes. For a builder, use labels they can find in the code, CLI, issue or design brief. Keep one question per picture. Trace claims about current behavior to named sources and record them in PlantUML comments. Label a proposal, hypothesis, or example as such **inside the picture**. For a diagnosis, distinguish what the trace shows from a cause still being tested. For a design choice, use the same inputs and terms in each option.

For deployment, cloud, enterprise architecture and messaging diagrams, start with the [packaged examples](examples/). Replace example entities and connections with ones supported by the caller’s evidence.

Render with the [bundled PlantUML launcher](scripts/plantuml). Set `skill_dir` to the absolute directory containing this SKILL.md and run the launcher from the caller’s working directory. With mise available, first use can download the pinned Java and Graphviz runtimes. If downloads are restricted, provision them before rendering.

For a chat answer, use a temporary artifact the person can open. For project documentation, keep the source and image together in the project’s diagram directory. Write an editable `.puml` and render it locally, for example with `"$skill_dir/scripts/plantuml" -failfast2 -tsvg cleanup.puml`. Use local or bundled includes. If the renderer is missing or cannot load C4, the bundled `scripts/setup-plantuml` checks the available renderer and can install a verified copy. Run it with `--check` for a render test alone. Open the render at the width the reader will see. Follow the arrows, read the labels, and try to answer the original question from the picture. Repair and render again if a reader would have to guess. If rendering or inspection fails, call the source a draft and identify the missing check.

In chat, show the picture in the reply when supported. Otherwise link the image directly. Give a short text alternative stating the answer, link the editable source, and name the decision or next check when one remains. In a conversation about intent, point to the uncertain part and ask one concrete question, such as “Should the original photo stay in Downloads?” A reply can change a label, branch, or outcome. Redraw the affected part and show the revised result. If the person asked for a preview, stop there so they can check it.

For a lasting guide or handoff, put the same material where the reader will look for it. An existing document is optional. Use `illustrate-doc` when the caller specifically wants an image embedded beside an existing passage.
