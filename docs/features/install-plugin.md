---
kind: feature
status: active
last_verified: 2026-12-11
actors: [human]
surfaces: [cli]
---

# Install the plugin from one script

`sh install.sh` copies this checkout once and registers the agent hosts you select.

## Agent Index

- **Kind:** feature
- **Status:** active
- **Read when:** Installing, uninstalling, or checking the host registration contract.

## Sub-features

- `feat.install` (`human` / `cli`) Copy the plugin once and register the selected hosts.

## How to get to it

From the checkout root, run `sh install.sh`. With no flags it registers each of Claude Code, Codex, Grok, and Antigravity whose CLI is on PATH. The [installation guide](../install.md) lists the flags.

## Driving it

Run the contract test from the checkout root. The mise development environment supplies `just` and `jq`. The test also needs Perl and the Antigravity CLI on PATH. Stub hosts record the calls. After `--host none`, the test runs real `agy plugin validate --strict` on the staged plugin. A temporary data directory keeps this check from registering the agent CLIs on this machine.

```sh
mise -E dev exec -- sh tests/test_install.sh
```

The test exits 0 when every case below holds.

A first `--host all` replaces the old Claude marketplace path and the old Codex marketplace root with the staged `current` directory. It uninstalls three Grok entries and leaves one. It records Antigravity as `current/plugin`. The call log contains `claude plugin marketplace remove`, `codex plugin marketplace add`, and `grok plugin uninstall`.

A second `--host all` updates the Claude marketplace, leaves that one Grok entry, and reuses the same staged version. Changing a plugin file switches `current` to the updated version and preserves the previous copy. If Antigravity rejects a candidate, the installer leaves `current` in place and stops before registering any host.

Automatic selection with only `claude` on PATH calls Claude, prints `Skipped codex`, and does not call Codex, Grok, or Antigravity. `--host all` with those three CLIs missing exits 1 before any copy.

`--host none` calls no host and stages `current/plugin/.antigravity-plugin/plugin.json`.

The dry run in the test is `--dry-run --host all --check-renderer --install-plantuml`. It creates no stage and calls no host. It prints the stage plan, `--check-bundled`, and `setup-plantuml`.

Uninstalling Claude leaves the Claude marketplace path empty, leaves the staged copy, and leaves an unrelated file in the data directory. Uninstalling with `--host none` removes the staged copy and leaves that unrelated file.

An unknown flag exits 2 and prints usage. `--uninstall` together with `--install-plantuml` exits 2. A positional host still installs and warns that the form is deprecated.

When the stub fails `codex plugin marketplace add`, the installer exits 1. The log contains that add and does not contain `codex plugin add`. `just install -- --dry-run --host none` prints the stage plan and does not create the data directory.

## Gotchas

With no supported CLI on PATH, `sh install.sh` exits 1 before any copy. `--host all` exits 1 before copying when any of the four CLIs is missing.

A failed Codex marketplace add stops the installer before it adds the plugin.

Grok removes every matching entry, then installs the staged plugin with `--trust`. Antigravity runs `agy plugin validate --strict` on the temporary copy before publishing it.
