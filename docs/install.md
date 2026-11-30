---
kind: guide
status: active
last_verified: 2026-11-30
---

# Install agentic-diagramming for your agent

Start in the [agentic-diagramming checkout](https://github.com/sengine-team/agentic-diagramming) with your agent’s CLI on PATH. On WSL 2, use the Linux distribution where your agent runs.

Use the command for your agent below. If you use mise to supply Just, prefix the command with `mise exec --`, for example `mise exec -- just install codex`.

Each host installs the PlantUML JAR and the architecture examples with the skills.

If your agent still lists the earlier `diagramming` plugin, remove it through that host’s plugin manager after verifying the new installation.

| Agent | Run | What the recipe does |
| --- | --- | --- |
| Claude Code | `just install claude` | Installs `agentic-diagramming` from this checkout’s marketplace. |
| Codex | `just install codex` | Registers this checkout as a marketplace, then adds `agentic-diagramming@agentic-diagramming-local`. |
| Grok | `just install grok` | Installs this checkout’s `plugin/` directory and grants trust with `--trust`. |
| Antigravity | `just install agy` | Installs this checkout’s `plugin/` directory. |

For another agent, follow the [instructions for using the skills directly](../README.md#use-another-agent).

## Check your first diagram

1. Put mise on your agent’s PATH so the launcher can fetch the pinned Java and Graphviz versions on first use. For a machine without mise, see [how to use system tools](../README.md#use-existing-tools-or-system-packages).
2. Start a fresh agent session in the project where you want the diagram and try this prompt.

   > Use explain-with-plantuml to show me what happens to a photo if I copy it into an album or move it there. Show me both outcomes before changing any files.

3. Open the image or image link in the reply. You should be able to tell which choice keeps the original in place. The reply should also link the editable PlantUML source.

If the skill is missing, check that you selected the correct host and started a fresh session in the same environment. If rendering fails, ask the agent to run the installed explanation skill’s `scripts/plantuml -testdot` from your project. That tests the bundled renderer’s connection to Graphviz.
