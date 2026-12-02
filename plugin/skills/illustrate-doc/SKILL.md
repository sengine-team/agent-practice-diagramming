---
name: illustrate-doc
description: Use when a reader needs a diagram beside a particular document passage. Give the document and the reader's question to get a source-checked illustration and a text alternative.
---

# Illustrate a passage

Start with the document and the question its reader needs to answer. Locate the paragraph where the reader faces that question. Read its surrounding section and follow the specific references needed to check the answer.

For a handoff from a planner or Agent Practice Architecture, use the selected passage and any supplied diagram kind. Check the evidence for the reader's question and return the result to the caller so it can resume its work.

1. **Choose what to show.** Write the answer in one sentence. Pick a C4 view for boundaries, a sequence for message order, a decision flow for a choice, or a state diagram for the life of one thing. The [diagram guide](references/diagram-guide.md) gives selection rules and PlantUML examples. If the passage already answers the question clearly and a picture adds nothing, explain that judgment.
2. **Check the relationships.** Trace every arrow, condition, boundary and ordering claim to a document heading, configuration key, test or implementation symbol. Record the locations in short comments in the diagram source. Distinguish intended behavior from observed behavior if the sources disagree. Narrow the picture or flag the unresolved relationship before drawing it.
3. **Render one answer.** Use the project’s diagram directory and renderer where available. Otherwise keep the editable source and matching SVG in a diagrams directory near the document. Set `skill_dir` to the absolute directory containing this SKILL.md. From the document directory, run the [bundled launcher](../explain-with-plantuml/scripts/plantuml), for example `"$skill_dir/../explain-with-plantuml/scripts/plantuml" -failfast2 -tsvg diagrams/reminder.puml`. Use local includes or the bundled standard library. Check the exit status and the newly generated image.
4. **Read the actual picture.** Open the render at the document's reading width. Follow each path as the reader would. Check labels, arrowheads, branches, contrast and clipping. Read the answer back against the evidence. Shorten labels, change the layout or split the question if the reader must zoom or guess. The [render fixes](../explain-with-plantuml/references/render-fixes.md) list the layout change for each problem. Render and look again after edits.
5. **Embed it at the passage.** Put the rendered image directly after the paragraph it explains. Use a relative link and alt text that answers the question in reading order, including meaningful branches or timing. If the answer needs several sentences, give the longer description in adjacent text. Link the editable source. Preview or resolve the image from the document and read the passage with the image hidden. On a rerun, update the existing illustration in place.

Return the passage location, diagram kind, source and rendered paths, evidence used, and the rendering and readability checks performed. If rendering or inspection fails, leave the passage usable with its text. Keep any draft source and unverified image out of the passage. For an optional illustration, return the text answer so the caller can continue. For a required illustration, including an explicit request to render, report the failed command or unavailable check and mark delivery incomplete.
