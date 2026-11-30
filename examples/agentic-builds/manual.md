## Point agents to the pytest recipe

Install the plugin and enable its hook through the host's hook controls.
Place this comment immediately above exactly one variadic pytest recipe in
the root justfile. Keep the existing recipe body, including any scratch
wrapper.

```just
# agentic-builds: pytest
test *args:
```

From the justfile directory, an agent shell call such as
`pytest -k 'one or two' -v` gets the suggestion
`just test -k 'one or two' -v`. The hook uses the name on the annotated recipe
and supports simple calls through `python -m pytest`, `python3 -m pytest`,
and `uv run`. It skips help, version checks, and shell syntax such as
pipelines or redirects. The host still handles execution and approval.
Antigravity delivers the reminder on the next model invocation in the same
conversation.

![For a matching command, Antigravity’s hook saves the reminder under the conversation ID. On that conversation’s next model call, the delivery hook reads and removes the reminder and returns it for injection.](diagrams/reminder-delivery.svg)

[Diagram source](diagrams/reminder-delivery.puml)

If the reminder stays quiet, check the hook's enablement and the shell
call's working directory. Check that the annotation is flush left and sits
directly above the variadic recipe. Remove the annotation to opt out for the
project. The recipe remains available when the hook is off.

[Source guide at the illustrated revision](https://github.com/sengine-team/agentic-builds/blob/8463da9ab10e9df6aa48a94cb5c51c35d7eb1cb9/docs/manual.md)
