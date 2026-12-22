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

**Deployment.** Name the hosts and processes that change, and what runs where. This generic form needs no icons. For cloud resources, vendor icons or messaging, start from the [packaged examples](../examples/) instead.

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

**Dependencies over time.** Use a gantt chart when dates or durations matter. Each bar is a deliverable. A `starts at [A]'s end` line records each prerequisite.

```plantuml
@startgantt
[Write parser] requires 3 days
[Write CLI] requires 2 days
[Write CLI] starts at [Write parser]'s end
@endgantt
```

When dates do not matter, draw a component diagram instead. Put deliverables on the nodes and prerequisites on the arrows. Mark the next task that can start with a stereotype and a color.

```plantuml
@startuml
left to right direction
component "Parser" as parser
component "CLI" as cli <<next>> #LightGreen
component "Release" as release
parser --> cli : done, unblocks
cli --> release : needed before
@enduml
```
