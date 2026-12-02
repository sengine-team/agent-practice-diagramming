# Match the drawing to the reader's question

| Reader asks | Draw | What to verify |
| --- | --- | --- |
| Who uses this system? What runs inside it? | One C4 level | Which system owns each part, which parts run separately, and who uses what |
| When does a consumer see a message? | Sequence | Senders, receivers, ordering guarantees and delivery conditions |
| Which path should I take? | Activity or decision flow | The actual predicate, labels on each exit, and where each path ends or rejoins |
| When can this object change status? | State transition | One object's stable states, the event or guard on each transition, and any retry or terminal state |

**C4.** Start at system context for people and external systems. Zoom to containers for separately runnable applications or data stores. Zoom to components for responsibilities inside one container. Code-level detail belongs only where it answers the question. Label relationships with verbs and add protocols only where the source identifies them. Reuse names across levels. The bundled JAR supplies the C4 includes. For cloud resources, vendor icons or messaging, use the [architecture examples](../../explain-with-plantuml/examples/). For data flow, a generic host and process deployment, or dependencies, see [notation](../../explain-with-plantuml/references/notation.md).

```plantuml
@startuml
!include <C4/C4_Context>
Person(editor, "Editor")
System(catalog, "Catalog", "Stores book records")
Rel(editor, catalog, "Corrects book records")
@enduml
```

**Sequences.** Each lifeline represents a participant. Read messages top to bottom. An open arrowhead can mark an asynchronous send. A worker can consume a message later without replying to its producer. Add a return only when the sources show one. Use `alt`, `opt` and `loop` for verified branches, optional messages and repetitions. If concurrent messages have no ordering guarantee, show that explicitly or omit their relative order.

```plantuml
@startuml
participant Importer
queue Inbox
participant Worker
Importer ->> Inbox : Publish job
Inbox ->> Worker : Deliver job
@enduml
```

**Decision flows.** Make the decision a question and name both exits. Include the outcome of a skipped action. A list of commands that everyone runs in the same order usually reads better as prose.

```plantuml
@startuml
start
if (Already indexed?) then (yes)
  :Reuse index;
else (no)
  :Build index;
endif
stop
@enduml
```

**State transitions.** Name states with terms that describe the object between events. Put the event on the arrow. A retry can return to a previous state. Show an end only when the source establishes it.

```plantuml
@startuml
[*] --> Draft
Draft --> Published : Approve
Published --> Withdrawn : Withdraw
@enduml
```

These small examples illustrate notation. Check each claim anew for the document in hand.

### Choose the view that explains a cleanup race

A builder asks whether cleanup can delete a directory while a test is using it. The inputs are two actors, one marked directory, and two possible times for a cleanup attempt. A state diagram could show which directories qualify for deletion. Choose a sequence here because the builder needs to see what happens when the wrapper and cleaner both want the same directory.

In the source repository, not the installed plugin, read `scripts/with-build-scratch` and `scripts/clean-build-scratch`. The wrapper acquires the lock before it writes the marker. A cleaner that finds the lock busy skips that directory. Draw a second cleanup attempt after release. Show the cleaner acquiring the lock and checking directory identity, owner and marker before removal. An arrow directly from “test exits” to “delete” would promise automatic cleanup.

Check the prediction against `tests/check-scratch.sh`, also in the source repository. One run has finished while an outer and an inner run are active. The same cleanup invocation removes the finished directory and leaves both active directories with their markers. That mixed outcome checks whether the picture makes clear that the cleaner tries each directory separately. The worked sequence is in `examples/builder-discussion/cleanup-lock.puml` in the source repository.

### Decide where a message trace ends

A builder asks when fulfillment starts after an order is accepted. Read the [messaging example](../../explain-with-plantuml/examples/messaging.puml). It names the “Order accepted” message and the “Fulfillment queue” channel. The only relationship is a send. Use that small picture to answer where the message goes. Extending it with a worker lifeline would answer more of the builder's question, but every receive, retry and acknowledgment would need evidence from the consumer. With the supplied input, the trace ends at the channel and the start of fulfillment remains unknown. To extend the trace, look for the handler that receives this message and the operation it performs first.
