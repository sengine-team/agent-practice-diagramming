# Notation for the less common pictures

These examples show syntax only. Draw the real names, data and order from the caller's evidence. For C4, sequence, activity and state notation, see the [diagram guide](../../illustrate-doc/references/diagram-guide.md). For wireframes, see the [Salt guide](salt-wireframes.md) and its [recipes](../examples/salt-patterns/README.md).

**Data flow.** Name the producer, store and consumer, and label each arrow with the data it carries.

```plantuml
@startuml
left to right direction
component "Import worker" as worker
database "Notebook store" as store
component "Editor sidebar" as sidebar
worker --> store : saves counts
store --> sidebar : loads counts on open
@enduml
```

**Deployment.** Name the hosts and processes that change, and what runs where.

```plantuml
@startuml
node "Agent host" {
  component "Skill" as skill
}
node "Renderer" {
  artifact "plantuml.jar" as jar
}
skill --> jar : runs with java
@enduml
```

**Dependencies over time.** Use a gantt chart when dates or durations matter. Put deliverables on bars and prerequisites on links.

```plantuml
@startgantt
[Write parser] requires 3 days
[Write CLI] requires 2 days
[Write CLI] starts at [Write parser]'s end
@endgantt
```

When dates do not matter, draw a component or activity diagram instead. Put deliverables on the nodes and prerequisites on the arrows, and mark the next task that can start.
