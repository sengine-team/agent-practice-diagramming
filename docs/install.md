---
kind: guide
status: active
last_verified: 2026-12-11
---

# Install Agent Practice Diagramming for your agent

This guide takes you from an empty machine to a rendered first diagram in Claude Code, Codex, Grok or Antigravity. You clone the repository, set up the renderer, check a render, and then install the plugin.

The plugin runs on Linux and macOS, and on Windows inside WSL 2. It already includes the PlantUML JAR. You provide Java and Graphviz, either through mise or through your system packages.

## What you need

| Need | Version or note |
| --- | --- |
| Your agent’s CLI | `claude`, `codex`, `grok` or `agy`, installed and signed in |
| Git and the GitHub CLI | Any recent version, signed in to an account that can read the private repository |
| Renderer tools | Either mise 2026.11.10 or newer, or Java 17 or newer plus Graphviz and fonts |
| Shell | Any POSIX `sh` and Perl 5 with Digest::SHA for staging. Host registration also requires `jq`. Just is optional. |

## Prepare your shell

Use one terminal environment for Git, your agent’s CLI and the renderer. The agent inherits PATH and environment variables from the shell that starts it.

### Set up WSL 2 on Windows

On Windows, open PowerShell as Administrator and install Ubuntu under WSL. Restart Windows if prompted. [Microsoft’s WSL install guide](https://learn.microsoft.com/en-us/windows/wsl/install)

```powershell
wsl --install -d Ubuntu
```

Then check the WSL version and open Ubuntu.

```powershell
wsl --list --verbose
wsl -d Ubuntu
```

The Ubuntu row should show version 2. If it shows version 1, run `wsl --set-version Ubuntu 2` in PowerShell before opening Ubuntu. Set up the Linux user when Ubuntu first starts. Run every later step inside Ubuntu, and run `cd "$HOME"` before cloning so the checkout lives in your Linux home directory. [WSL version commands](https://learn.microsoft.com/en-us/windows/wsl/basic-commands) · [WSL file storage guidance](https://learn.microsoft.com/en-us/windows/wsl/filesystems)

### Install Git and the GitHub CLI

On Ubuntu or Debian, run these commands as root, either with `sudo` in front of each one or in a root shell. Then continue as your normal user. In WSL, open a root shell from PowerShell with `wsl -d Ubuntu -u root` and run `exit` when you finish. If your release lacks the `gh` package, follow the [GitHub CLI packages for Linux](https://github.com/cli/cli/blob/trunk/docs/install_linux.md).

```sh
apt update
apt install git gh curl
```

On macOS, install [Homebrew](https://docs.brew.sh/Installation) and follow its instructions to put `brew` on PATH. Then install Git and the GitHub CLI.

```sh
brew install git gh
```

On other Linux systems, use your distribution’s package manager.

## Clone the private repository

Sign in with a GitHub account that can read the repository, then clone it. If you already have a checkout, open its root and skip to the next section. [GitHub CLI authentication](https://cli.github.com/manual/gh_auth_login) · [GitHub CLI clone](https://cli.github.com/manual/gh_repo_clone)

```sh
gh auth login --hostname github.com
gh repo clone sengine-team/agent-practice-diagramming
cd agent-practice-diagramming
```

Run every later command from this checkout root unless a step says otherwise.

## Choose your renderer tools

The [bundled launcher](../plugin/skills/explain-with-plantuml/scripts/plantuml) picks its tools in this order:

1. If mise is on PATH and `AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS` is not `1`, it asks mise for the pinned Java and Graphviz. It installs them on first use if they are missing.
2. Otherwise it uses `java` and `dot` from PATH.

Use mise unless you already manage Java and Graphviz yourself. Mise pins the versions the tests use: OpenJDK 21.0.13.1 and Graphviz 14.1.2 from conda-forge.

### Use mise

Install mise 2026.11.10 or newer, and compare the `mise --version` output with that number. An older mise refuses the checkout’s config because it sets `min_version`. Upgrade it the way you installed it, for example `brew upgrade mise` on macOS. On Linux, including Ubuntu in WSL 2, the official installer puts mise in `$HOME/.local/bin`. Add that directory to PATH in the startup file of the shell that starts your agent. [mise installation and PATH setup](https://mise.jdx.dev/installing-mise.html)

```sh
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"
mise --version
```

On macOS, you can install mise with Homebrew instead. [mise on Homebrew](https://formulae.brew.sh/formula/mise)

```sh
brew install mise
mise --version
```

Review the two mise config files, trust them, and install the pinned tools. The root file pins Just and adds the skill scripts to PATH. The runtime file pins Java and Graphviz. Until you trust the root file, mise refuses to run `java`, `just` or `mise exec` inside the checkout. [mise trust](https://mise.jdx.dev/cli/trust.html)

```sh
cat mise.toml plugin/skills/explain-with-plantuml/runtime/mise.toml
mise trust mise.toml
mise trust plugin/skills/explain-with-plantuml/runtime/mise.toml
mise install
mise exec -- just --version
```

The last command prints `just 1.59.0`. A first `mise install` downloads Java and Graphviz, which took 8 seconds in our test. After that, renders work offline.

Keep `mise` on the PATH of the shell that starts your agent. The installed plugin calls mise for its own copy of the runtime config. That copy needs no `mise trust`, because it only pins tools. In our test, the copies installed by Codex, Grok and Antigravity rendered with their runtime config untrusted.

### Use Java and Graphviz from system packages

Install Java 17 or newer, Graphviz, and fonts such as DejaVu. The agent must find `java` and `dot` on PATH. [PlantUML setup](https://plantuml.com/starting) · [Graphviz downloads](https://graphviz.org/download/)

On Ubuntu 24.04 or newer, or Debian 12 or newer, run these commands as root, with `sudo` or in a root shell. On Ubuntu 22.04, use `openjdk-17-jre-headless` in place of `default-jre-headless`. [Debian Java runtime](https://packages.debian.org/bookworm/default-jre-headless) · [Ubuntu OpenJDK packages](https://launchpad.net/ubuntu/+source/openjdk-17)

```sh
apt update
apt install default-jre-headless graphviz fonts-dejavu-core
```

On macOS, install the Homebrew packages and put the versioned Java on PATH. Keep that export in the shell that starts your agent. [Homebrew OpenJDK 21](https://formulae.brew.sh/formula/openjdk%4021) · [Homebrew Graphviz](https://formulae.brew.sh/formula/graphviz) · [Homebrew DejaVu fonts](https://formulae.brew.sh/cask/font-dejavu)

```sh
brew install openjdk@21 graphviz
brew install --cask font-dejavu
export PATH="$(brew --prefix openjdk@21)/bin:$PATH"
```

Back in your normal user shell, check both tools. If mise is also on PATH, set the system-tools flag so the launcher skips mise. Put the export in the startup file of the shell that starts your agent, because the agent must inherit it.

```sh
java -version
dot -V
export AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS=1
```

Make sure `java` is a real Java and not a mise shim. Run `command -v java`. A path under `mise/shims` means mise will still answer for `java`. Put your system Java earlier on PATH.

## Check your first diagram

Render a copy of the photo example with the bundled launcher. Run this in the shell you prepared above.

```sh
preview_dir=$(mktemp -d "${TMPDIR:-/tmp}/agent-practice-diagramming.XXXXXXXX")
cp examples/agent-conversation/photo-choice.puml "$preview_dir/"
plugin/skills/explain-with-plantuml/scripts/plantuml -failfast2 -tsvg "$preview_dir/photo-choice.puml"
test -s "$preview_dir/photo-choice.svg" && printf '%s\n' "$preview_dir/photo-choice.svg"
```

The last line prints the path of the new SVG. Open it in a browser. It should show two outcomes: copying keeps the original in Downloads, and moving leaves the photo only in Trip / July 12.

Two more checks confirm the launcher is complete. Both exit with status 0.

```sh
plugin/skills/explain-with-plantuml/scripts/setup-plantuml --check-bundled
plugin/skills/explain-with-plantuml/scripts/plantuml -testdot
```

- `--check-bundled` renders a small [C4](https://c4model.com/) architecture diagram with the bundled launcher. C4 diagrams use PlantUML’s standard library, so this also checks the bundled includes. It prints `Verified C4 rendering with plugin/skills/explain-with-plantuml/scripts/plantuml`.
- `-testdot` checks the Graphviz connection. It prints the Graphviz version and `Installation seems OK. File generation OK`.

## Install the plugin

Run `sh install.sh` from the checkout root. It installs the plugin for every one of Claude Code, Codex, Grok and Antigravity whose CLI is on PATH. It copies this checkout to `~/.local/share/agent-practices/agent-practice-diagramming/current` and points those hosts at that copy. If `XDG_DATA_HOME` is set, the copy lives under that directory instead.

Run it again after you change the checkout. The installer publishes the new files and moves the `current` link. Older copies stay under `versions/`.

| What you want | Command |
| --- | --- |
| Every host on PATH | `sh install.sh` |
| One host | `sh install.sh --host claude` |
| Several hosts | `sh install.sh --host claude,codex` |
| A copy, and no host | `sh install.sh --host none` |
| The plan, and no changes | `sh install.sh --dry-run` |
| Remove this plugin | `sh install.sh --uninstall` |

The host names are `claude`, `codex`, `grok` and `agy`. `--host all` requires all four CLIs. If one is missing, the installer exits 1 and copies nothing. With no `--host`, a missing CLI is skipped. If none of the four is on PATH, the installer exits 1.

Just runs the same script. `just install` installs every host on PATH. Put installer flags after `--`, because Just treats `--dry-run` as its own flag and then passes that `--` through.

```sh
just install -- --host codex
just install -- --dry-run
```

If mise supplies Just, run `mise exec -- just install -- --host codex`.

`sh install.sh claude` still installs Claude Code. It prints `positional host is deprecated` on standard error. Prefer `--host`.

`--check-renderer` runs the bundled renderer check before the copy. `--install-plantuml` runs `setup-plantuml` after a successful install. `--uninstall` together with `--install-plantuml` exits 2.

Exit status 0 means the command finished. Exit status 1 means a required CLI was missing or a command failed. Exit status 2 means the flags were not valid. Registering a host needs `jq` on PATH.

### What the installer runs

The installer copies `.claude-plugin`, `.agents` and `plugin` into the shared directory, then registers each selected host.

| Agent | What the installer runs | Where the host keeps the plugin |
| --- | --- | --- |
| Claude Code | Updates marketplace `agent-practice-diagramming-local` when it already points at `current`. Otherwise it removes that marketplace and runs `claude plugin marketplace add --scope user` on `current`. Then it installs or updates `agent-practice-diagramming@agent-practice-diagramming-local`. | Reads the staged `plugin/` folder |
| Codex | Runs `codex plugin marketplace add` on `current` when the marketplace root differs. Then it runs `codex plugin add` only when the plugin is not already listed. | Copies it to `~/.codex/plugins/cache/` |
| Grok | Uninstalls every `agent-practice-diagramming` entry, then runs `grok plugin install` on the staged `plugin/` with `--trust`. | Copies it to `~/.grok/installed-plugins/` |
| Antigravity | Runs `agy plugin validate --strict` on the temporary copy before publication, then runs `agy plugin install` on `current/plugin`. | Copies it to `~/.gemini/config/plugins/` |

If the Codex marketplace add fails, the installer exits 1 and does not run `codex plugin add`. If a Claude plugin update fails, the installer tries a user-scoped install. An unrecovered host failure exits 1.

Pulling new files does not change what a host already loaded. See [update after you pull new changes](#update-after-you-pull-new-changes).

### Check that the host sees the plugin

| Agent | Command | What to look for |
| --- | --- | --- |
| Claude Code | `claude plugin list` | `agent-practice-diagramming@agent-practice-diagramming-local`, version 0.4.0, `Status: ✔ enabled` |
| Codex | `codex plugin list` | `agent-practice-diagramming@agent-practice-diagramming-local` with status `installed, enabled` |
| Grok | `grok plugin list` | `agent-practice-diagramming`, with a source path ending in `current/plugin` |
| Antigravity | `agy plugin list` | `agent-practice-diagramming (enabled, 0.4.0)` with `Components: 3 skills` |

For an agent without a plugin system, follow [use the skills directly](usage.md#use-the-skills-directly).

## Try all three skills

Start a new agent session from the same shell so the agent inherits PATH and any system-tools flag.

1. **Explain a choice.** Paste: “Use explain-with-plantuml to show what happens if I copy a photo to an album or move it there. Show both outcomes before changing any photos.” The reply should show the diagram, or link to the SVG if your agent cannot show images, and link to its editable source.
2. **Illustrate a passage.** Follow the [practice exercise](usage.md#put-a-picture-beside-a-passage). It starts from a text-only manual. Check that the new image and source links open and that the alt text says when the counts appear.
3. **Survey a repository.** Paste: “Use scan-diagrams on this checkout. Suggest three places where diagrams would answer a reader’s question. Give the file, passage, question and diagram type for each.” Check that each suggestion points to a specific passage.

The [usage guide](usage.md) explains what each skill does, which files it writes and how to check them.

## Update after you pull new changes

Pull the checkout, then run the installer again. It publishes the new files and registers each host that is on PATH. Grok is left with one `agent-practice-diagramming` entry. Then start a new agent session.

```sh
git pull
sh install.sh
```

## Upgrade from the old `diagramming` plugin

The plugin was named `diagramming` and later `agentic-diagramming`. If your host still has an old name, the agent sees two copies of each skill. Install the new plugin first, check it with the commands above, and then remove the old one.

| Agent | Remove `diagramming` | Remove `agentic-diagramming` |
| --- | --- | --- |
| Claude Code | `claude plugin uninstall diagramming@diagramming-local`, then `claude plugin marketplace remove diagramming-local` | `claude plugin uninstall agentic-diagramming@agentic-diagramming-local`, then `claude plugin marketplace remove agentic-diagramming-local` |
| Codex | `codex plugin remove diagramming@diagramming-local`, then `codex plugin marketplace remove diagramming-local` | `codex plugin remove agentic-diagramming@agentic-diagramming-local`, then `codex plugin marketplace remove agentic-diagramming-local` |
| Grok | `grok plugin uninstall diagramming` | `grok plugin uninstall agentic-diagramming` |
| Antigravity | `agy plugin uninstall diagramming` | `agy plugin uninstall agentic-diagramming` |

Run your host’s list command afterwards. Only `agent-practice-diagramming` should remain. We ran the `diagramming` commands on all four hosts. The `agentic-diagramming` names come from the earlier release and were not run. Remove only the names your host lists. A “not found” message for a name you never installed is harmless. If you set `AGENTIC_DIAGRAMMING_USE_SYSTEM_TOOLS` for the old plugin, rename it to `AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS`.

## Remove the plugin

`sh install.sh --uninstall` removes this plugin from every host on PATH. Add `--host` to remove one host and leave the shared copy in place. With no `--host`, or with `--host all` or `--host none`, it also deletes `agent-practices/agent-practice-diagramming` under your data directory. It does not remove other plugins.

If you ran `setup-plantuml` to add a standalone `plantuml` command, also delete `$HOME/.local/bin/plantuml` and `$HOME/.local/share/agent-practice-diagramming`, or the same paths under your `PLANTUML_PREFIX`.

## Fix a setup or render problem

Find the message you see in the left column.

| Message or symptom | Cause | Fix |
| --- | --- | --- |
| `mise ERROR error parsing config file: …/mise.toml` followed by `Config files in …/mise.toml are not trusted.` | You have not trusted the checkout’s mise config. Any mise tool run inside the checkout fails, including `java`, `dot` and `just`. | Review the file, then run `mise trust mise.toml` and `mise trust plugin/skills/explain-with-plantuml/runtime/mise.toml` from the checkout root. |
| `mise ERROR java is a mise bin however it is not currently active` or `shim fallback recursion detected for java` | `java` on PATH is a mise shim, and mise has no active Java for the current folder because the checkout's `mise.toml` is untrusted. Both messages were seen in this checkout on 2026-12-01 with the config untrusted: `mise which java` printed the first, and `just test` printed the second. | Trust the configs as above, then rerun. For one run without changing trust, prefix the command with `MISE_TRUSTED_CONFIG_PATHS=$PWD`. With system tools, run `command -v java`. A path containing `mise/shims` means mise still answers for `java`, so put your real Java earlier on PATH. |
| `Put Java and Graphviz dot on PATH, or use mise with AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS unset.` | The launcher is using system tools, and `java` or `dot` is missing from PATH. | Install Graphviz or Java, or run `unset AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS` with mise on PATH. |
| `The bundled launcher failed the C4 render.` | `setup-plantuml --check-bundled` could not render. The launcher’s own error appears above it. | Fix the error printed above, then run `plugin/skills/explain-with-plantuml/scripts/plantuml -testdot`. |
| Diagrams render, but labels are missing or garbled | No usable fonts. | Install fonts such as DejaVu, as in the system-package steps. |
| `install.sh: claude is not on PATH` and exit status 1 | You named Claude with `--host`, or you used `--host all`, and `claude` is not on PATH. The same wording applies to `codex`, `grok` and `agy`. | Install that CLI, or run `sh install.sh` so only the CLIs on PATH are installed. |
| `install.sh: no supported agent CLI is on PATH` and exit status 1 | `sh install.sh` found none of `claude`, `codex`, `grok` or `agy`. | Install one of those CLIs, or run `sh install.sh --host none` to copy the plugin without registering it. |
| `install.sh: jq is required to register agent plugins` | A host was selected and `jq` is not on PATH. | Install `jq`, then rerun. |
| `install.sh: command failed` naming `codex plugin marketplace add`, with exit status 1 | Codex rejected the marketplace add. The installer stops before `codex plugin add`. | Fix the Codex error named above that line, then run `sh install.sh` again. |
| The agent does not know the skill | The session started before the install, or the plugin is disabled. | Check with your host’s list command and start a new session. On Windows, run the agent in the same WSL 2 distribution as the install. |
| The checkout renders, but the agent cannot | The agent started from a shell with a different PATH or without the system-tools flag. | Start the agent from the shell where the render check passed. |
| `gh` cannot find the repository | The signed-in account cannot read the private repository. | Run `gh auth status --hostname github.com` and sign in with an account that has access. |
| mise cannot download Java or Graphviz | No network access, or a proxy blocks conda-forge. | Fix network access, or use the system packages and set `AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS=1`. |

## Add an optional plantuml command to PATH

If you use system tools and want a standalone `plantuml` command, run `setup-plantuml` without options. It reuses a working `plantuml` already on PATH. Otherwise it verifies the bundled JAR’s SHA-256 and installs a launcher, the JAR and its license notices. On Linux it needs `sha256sum` or `shasum`.

```sh
plugin/skills/explain-with-plantuml/scripts/setup-plantuml
export PATH="$HOME/.local/bin:$PATH"
plugin/skills/explain-with-plantuml/scripts/setup-plantuml --check
```

By default the launcher goes in `$HOME/.local/bin` and the JAR in `$HOME/.local/share/agent-practice-diagramming`. To choose another place, set `PLANTUML_PREFIX` to an absolute directory first, and put its `bin` folder on PATH.

| Command | What it does |
| --- | --- |
| `setup-plantuml` | Installs or reuses a `plantuml` command and renders a C4 test diagram. It prints `Verified <path>/plantuml. Put <path> first on PATH for your agent.` |
| `setup-plantuml --check` | Renders the C4 test diagram with the `plantuml` on PATH and installs nothing. Without one, it prints `No working plantuml on PATH. Run setup-plantuml without --check.` and exits with status 1. |
| `setup-plantuml --check-bundled` | Renders the C4 test diagram with the skill’s own launcher and installs nothing. |

Setup without options needs `dot` on PATH. Without it, setup prints `Install Graphviz and put dot on PATH.` A relative `PLANTUML_PREFIX` prints `PLANTUML_PREFIX must be an absolute directory.` and exits with status 2. If an existing launcher in the chosen prefix fails the render, setup asks you to repair it or pick another prefix.

## Render a diagram in native PowerShell

You can render with the bundled JAR from a Windows checkout without WSL. You need Java 17 or newer, Graphviz and fonts. Installing the plugin and running the skill launchers on Windows still needs WSL 2. To install Java and Graphviz with WinGet, run these commands. [OpenJDK on Windows](https://learn.microsoft.com/en-us/java/openjdk/install) · [Graphviz Windows downloads](https://graphviz.org/download/#windows)

```powershell
winget install --id Microsoft.OpenJDK.21 --exact
winget install --id Graphviz.Graphviz --exact
```

Put `java.exe` and `dot.exe` on PATH and open a new PowerShell window. From the checkout root, render a temporary copy of the photo example.

```powershell
java -version
dot -V
$env:GRAPHVIZ_DOT = (Get-Command dot.exe -ErrorAction Stop).Source
$preview = New-Item -ItemType Directory -Path (Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString()))
$source = Join-Path $preview.FullName 'photo-choice.puml'
Copy-Item 'examples/agent-conversation/photo-choice.puml' $source
java '-Djava.awt.headless=true' -jar 'plugin/skills/explain-with-plantuml/runtime/plantuml.jar' -failfast2 -tsvg $source
if ($LASTEXITCODE -ne 0) { throw 'PlantUML render failed.' }
Get-Item (Join-Path $preview.FullName 'photo-choice.svg')
```

The last command lists the new SVG. Open it to check the two outcomes.
