---
name: explain-with-plantuml
description: Use when someone wants a PlantUML explanation, decision preview, failure trace, or standalone diagram, or when a planner or Agent Practice Architecture asks for a picture that answers a specific question.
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
| How would a builder use the proposed tool? | A Salt wireframe with the controls, command or output needed for one task. |
| Which design should we build? | Comparable views of the same scenario. Label the changed relationship, its consequence, and the decision still open. |
| What can the next builder start now? | A dependency diagram with deliverables on nodes, prerequisites on arrows, and the next unblocked task. Use a timeline when dates matter. |

Use the names the person recognizes. For a builder, use labels they can find in the code, CLI, issue or design brief. Keep one question per picture. Trace claims about current behavior to named sources and record them in PlantUML comments. Label a proposal, hypothesis, or example as such **inside the picture**. For a diagnosis, distinguish what the trace shows from a cause still being tested. For a design choice, use the same inputs and terms in each option.

For deployment, cloud, enterprise architecture and messaging diagrams, start with the [packaged examples](examples/). Replace example entities and connections with ones supported by the caller’s evidence.

Render with the [bundled PlantUML launcher](scripts/plantuml). Set `skill_dir` to the absolute directory containing this SKILL.md and run the launcher from the caller’s working directory. With mise available, first use can download the pinned Java and Graphviz runtimes. If downloads are restricted, provision them before rendering.

For a chat answer, use a temporary artifact the person can open. For project documentation, keep the source and image together in the project’s diagram directory. Write an editable `.puml` and render it locally, for example with `"$skill_dir/scripts/plantuml" -failfast2 -tsvg cleanup.puml`. Use local or bundled includes. Check the command's exit status and open the image from this run at the width the reader will see. Follow the arrows, read the labels, and answer the original question from the picture. Repair and render again if a reader would have to guess.

If an optional visual cannot be rendered or inspected, answer the question in text so the caller can continue. If a required image cannot be rendered or inspected, report the failed command or unavailable check and mark delivery incomplete. An explicit request to render makes the image required. Link any editable source as a draft. A pre-existing image cannot verify the current render. Run `"$skill_dir/scripts/setup-plantuml" --check-bundled` to render a C4 probe with the skill’s launcher. Use `"$skill_dir/scripts/plantuml" -testdot` to check its Graphviz connection. Run setup without `--check` only when installation is authorized.

In chat, show the picture in the reply when supported. Otherwise link the image directly. Give a short text alternative stating the answer, link the editable source, and name the decision or next check when one remains. For a handoff, return the answer, source and image paths when available, and render and inspection status to the caller so it can resume. In a conversation about intent, point to the uncertain part and ask one concrete question, such as “Should the original photo stay in Downloads?” A reply can change a label, branch, or outcome. Redraw the affected part and show the revised result. If the person asked for a preview, stop there so they can check it.

For a lasting guide or handoff, put the same material where the reader will look for it. An existing document is optional. Use `illustrate-doc` directly when the caller wants an image embedded beside a named passage.

### Revise a preview after the person chooses

“Group my trip photos by day. Show me first.” Use one input, `Downloads/beach.jpg`, dated July 12. Both options put a photo under `Trip/July 12`. A picture of that folder alone makes the options look identical. Include Downloads in each outcome. Copying keeps the original there and creates a second file. Moving leaves one file in the dated folder and removes it from Downloads.

“Keep the originals. Call the new folder Holiday.” Those words settle two choices. Replace the comparison with a preview that shows `Downloads/beach.jpg` still present and a copy at `Holiday/July 12/beach.jpg`. Read back both paths. A preview showing only the new folder would verify the rename while leaving the person's main concern unanswered. The source checkout pairs the two views in `examples/agent-conversation/photo-choice.puml` and `examples/agent-conversation/photo-plan.puml`.

### Trace a recovery across sessions

When a caller supplies a recovery wireframe, start the trace at the screen the person can actually reach after relaunch. In the [interrupted import example](examples/resume-import.svg), the person opens the library without a job link. Showing an interrupted row in Recent imports costs a row of screen space and lets them find import 042 without remembering its ID. A wireframe can show the Resume button. Use a flow when the question is how someone finds the job and checks what survived.

To try the design exercise, open the linked SVG and follow the arrows from relaunch. Import 042 has three files. A has saved, B needs a replacement source, and C is waiting. Find the route back to the interrupted job, the count before resume, and the point where the person selects B. Use the [editable source](examples/resume-import.puml) to revise the flow if a step is missing.

To test the proposed behavior in a product, prepare the interrupted job, a readable replacement for B, and a way to inspect saved item IDs. Follow the diagram. Before resuming, confirm that A appears once and record its ID. After completion, expect A, B and C once each, with A’s original ID. A total of three could also describe A, A and C. If IDs are inaccessible, check the names and counts and report that identity preservation remains unverified.
