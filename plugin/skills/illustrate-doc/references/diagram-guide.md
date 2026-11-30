# Match the drawing to the reader's question

| Reader asks | Draw | What to verify |
| --- | --- | --- |
| Who uses this system? What runs inside it? | One C4 level | Which system owns each part, which parts run separately, and who uses what |
| When does a consumer see a message? | Sequence | Senders, receivers, ordering guarantees and delivery conditions |
| Which path should I take? | Activity or decision flow | The actual predicate, labels on each exit, and where each path ends or rejoins |
| When can this object change status? | State transition | One object's stable states, the event or guard on each transition, and any retry or terminal state |

**C4.** Start at system context for people and external systems. Zoom to containers for separately runnable applications or data stores. Zoom to components for responsibilities inside one container. Code-level detail belongs only where it answers the question. Label relationships with verbs and add protocols only where the source identifies them. Reuse names across levels. The bundled JAR supplies the C4 includes. For a deployment, cloud resource or messaging question, use the [architecture examples](../../explain-with-plantuml/examples/).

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
