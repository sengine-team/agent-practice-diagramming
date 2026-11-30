---
kind: guide
status: active
last_verified: 2026-11-29
---

# Install Diagramming for your agent

Start in the Diagramming checkout with your agent’s CLI on PATH. On WSL 2, use the Linux distribution where your agent runs.

If you use mise, run `mise install`, then `mise exec -- sh`. Run the commands below in that shell. Mise supplies Just and the renderer. If you already manage those tools yourself, use your usual shell. [Set up PlantUML](../README.md#set-up-plantuml)

| Agent | Run | What the recipe does |
| --- | --- | --- |
| Claude Code | `just install claude` | Installs `diagramming` from this checkout’s marketplace. |
| Codex | `just install codex` | Registers this checkout as a marketplace, then adds `diagramming@diagramming-local`. |
| Grok | `just install grok` | Installs this checkout’s `plugin/` directory and grants trust with `--trust`. |
| Antigravity | `just install agy` | Installs this checkout’s `plugin/` directory. |

For another agent, follow the [instructions for using the skills directly](../README.md#use-another-agent).

## Check your first diagram

1. Set up the renderer in the same environment with `just setup-plantuml`. If setup prints a PATH instruction, apply it before starting the agent. Run `just setup-plantuml --check` to verify a render. See [PlantUML prerequisites for your platform](../README.md#set-up-plantuml).
2. Start a fresh agent session in the checkout and try this prompt.

   > Use explain-with-plantuml to show me what happens to a photo if I copy it into an album or move it there. Show me both outcomes before changing any files.

3. Open the image or image link in the reply. You should be able to tell which choice keeps the original in place. The reply should also link the editable PlantUML source.

If the skill is missing, check that you selected the correct host and started a fresh session in the same environment. If the skill loads and rendering fails, run `just setup-plantuml --check` from the checkout in the agent’s shell. That checks the PlantUML it can actually find.
