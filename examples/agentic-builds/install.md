# Install the Agentic Builds plugin

Run the install recipe from the root of a local Agentic Builds checkout.
You need `just` and your agent's CLI on `PATH`. The optional pytest reminder
also needs `python3` with Python 3.10 or later on the host's `PATH`.

## Choose your agent

Run one command for the agent you use.

| Agent | Command | What the recipe does |
| --- | --- | --- |
| Claude Code | `just install claude` | Installs `agentic-builds` from this checkout's marketplace. |
| Codex | `just install codex` | Registers this checkout as a marketplace, then adds `agentic-builds@agentic-builds-local`. |
| Grok | `just install grok` | Installs the local `plugin/` directory with `--trust`. |
| Antigravity | `just install agy` | Installs the local `plugin/` directory. |

The plugin contains an executable Python hook. Use your host's trust and
enablement controls if you want the reminder. The Grok install command
explicitly grants trust to this local plugin.

![Claude installs from the checkout’s marketplace. Codex registers the marketplace before adding the plugin. Grok and Antigravity install the plugin directory directly. Grok passes --trust.](diagrams/install-routes.svg)

[Diagram source](diagrams/install-routes.puml)

[Source guide at the illustrated revision](https://github.com/sengine-team/agentic-builds/blob/8463da9ab10e9df6aa48a94cb5c51c35d7eb1cb9/docs/install.md)
