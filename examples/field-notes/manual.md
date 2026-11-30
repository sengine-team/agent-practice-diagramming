# Read a Field Notes import summary

Field Notes is a fictional editor extension. After a folder import finishes,
the editor shows the summary the next time you open that notebook.

The import worker saves the number of added and skipped notes with the
notebook. When you open that notebook, the editor reads the saved summary
and shows both counts in its sidebar.

![The import worker saves the counts with the notebook when the import ends. When you next open that notebook, the editor loads the counts and shows them in the sidebar.](diagrams/import-summary.svg)

[Diagram source](diagrams/import-summary.puml)
