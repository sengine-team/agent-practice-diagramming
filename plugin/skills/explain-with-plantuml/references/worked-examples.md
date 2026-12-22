# Worked examples

Two cases show the guidance in [SKILL.md](../SKILL.md) applied: a preview revised after the person chooses, and a recovery traced across sessions.

## Revise a preview after the person chooses

“Group my trip photos by day. Show me first.” Use one input, `Downloads/beach.jpg`, dated July 12. Both options put a photo under `Trip/July 12`. A picture of that folder alone makes the options look identical. Include Downloads in each outcome. Copying keeps the original there and creates a second file. Moving leaves one file in the dated folder and removes it from Downloads.

“Keep the originals. Call the new folder Holiday.” Those words settle two choices. Replace the comparison with a preview that shows `Downloads/beach.jpg` still present and a copy at `Holiday/July 12/beach.jpg`. Read back both paths. A preview showing only the new folder would verify the rename while leaving the person's main concern unanswered. The source repository, not the installed plugin, pairs the two views in `examples/agent-conversation/photo-choice.puml` and `examples/agent-conversation/photo-plan.puml`.

## Trace a recovery across sessions

When a caller supplies a recovery wireframe, start the trace at the screen the person can actually reach after relaunch. In the [interrupted import example](../examples/resume-import.svg), the person opens the library without a job link. Showing an interrupted row in Recent imports costs a row of screen space and lets them find import 042 without remembering its ID. A wireframe can show the Resume button. Use a flow when the question is how someone finds the job and checks what survived.

What the picture lets the reader check: import 042 has three files. A has saved, B needs a replacement source, and C is waiting. Following the arrows from relaunch, the reader finds the route back to the job, the count before resume, and the point where they select B. Use the [editable source](../examples/resume-import.puml) to revise the flow if a step is missing.

The lesson for testing is that a count alone does not prove recovery. A total of three could mean A, B and C, or A twice and C. Check that A keeps its original ID after resume. If IDs are not visible, report identity preservation as unverified.
