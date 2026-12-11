---
kind: process
status: active
last_verified: 2026-12-11
---

# Diagramming prompts

Choose a prompt by where you want the result to appear.

| Feature | Result | Actors | Surfaces |
| --- | --- | --- | --- |
| [Draw a standalone diagram](draw-diagram.md) | A picture and a text answer in chat or a handoff | human, llm | skill |
| [Illustrate a passage](illustrate-passage.md) | A picture, alt text and source link beside a paragraph | human, llm | skill |
| [Scan for candidates](scan-candidates.md) | A ranked list of passages and the questions a diagram would answer | human, llm | skill |
| [Install the plugin from one script](install-plugin.md) | One staged copy, registered with the hosts you select | human | cli |

## Coverage

Complete for the three diagramming prompts and the installer. The checkout skills passed the [Field Notes exercise](../../.agents/skills/verify-app/SKILL.md) on 2026-12-11. The scan preserved the fixture. Both fresh sequence diagrams showed the sidebar timing. Both links resolved from the illustrated passage. The installer contract test passed the same day.

For host registration and runtime setup, see the [installation guide](../install.md).
