# Salt component recipes

The recipes use a fictional document library. Copy the closest `.puml` recipe and adapt its content to your product. To regenerate the SVGs, run `"$skill_dir/scripts/plantuml" -nometadata -tsvg *.puml` from this directory, with `skill_dir` set to the explain-with-plantuml skill directory. The [Salt guide](../../references/salt-wireframes.md) explains how to compose and review them. Put reusable regions in local `.iuml` procedures when a pane and a full screen share them. Every recipe here is a single file; the Salt guide shows the procedure form.

| Recipe | Native widgets and compositions | Files |
| --- | --- | --- |
| Navigation and page composition | Menu bar, tabs, tree, navigation pane, and content panel | [Source](navigation.puml) · [Render](navigation.svg) |
| Forms and decisions | Fields, checkboxes, radios, dropdown, filter toolbar, footer, and confirmation dialog | [Source](forms.puml) · [Render](forms.svg) |
| Data and feedback | Table, selection, disabled action, loading, empty, recovery, and success | [Source](states.puml) · [Render](states.svg) |
| Composed controls | Status chip, card, switch, segmented choice, progress, skeleton, pagination, splitter, toast, snackbar, and command palette | [Source](composed-controls.puml) · [Render](composed-controls.svg) |
| Transient panels | Drawer, anchored picker, tooltip, zoom toolbar, and schematic viewport | [Source](transient-panels.puml) · [Render](transient-panels.svg) |
| Batch review and editing | Selection scope, sortable header, editable cell, and partial batch failure | [Source](batch-and-grid.puml) · [Render](batch-and-grid.svg) |
| Searchable choice and reorder | Expanded combobox, scan strip, keyboard reorder, and editable range bounds | [Source](choose-and-reorder.puml) · [Render](choose-and-reorder.svg) |
| File intake and pre-submit review | File picker, drop alternative, per-file validation, answer summary, and partial intake | [Source](intake-and-review.puml) · [Render](intake-and-review.svg) |
| Folder access | Native picker handoff, access denial, and retained selection | [Source](folder-and-access.puml) · [Render](folder-and-access.svg) |
| Hierarchical selection | Treegrid, mixed parent state, and scoped batch actions | [Source](treegrid-selection.puml) · [Render](treegrid-selection.svg) |
| Interrupted work | Resumable import and stale edit with draft preservation | [Source](resume-and-conflict.puml) · [Render](resume-and-conflict.svg) |

