---
name: scan-diagrams
description: Use when asked to scan a repository for diagram opportunities and recommend passages to illustrate.
---

# Find passages that need a diagram

Read the root README and relevant documentation within the requested repository or subtree. Follow references into handlers, commands, configuration, queues, state definitions and tests. Look for a boundary readers must infer, a handoff spread across files, an alternate path, or a transition whose trigger is hard to find.

Return a short ranked list. For each candidate give the document and heading, a reader question, a diagram kind, the source locations supporting it and the reading difficulty the picture would resolve. Check existing images first and identify any that already answer the question. If none of the candidates adds information beyond the prose, say so.

The scan ends with recommendations. To illustrate a selected passage, pass its document and question to `illustrate-doc`.
