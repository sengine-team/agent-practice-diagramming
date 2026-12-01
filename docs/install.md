---
kind: guide
status: active
last_verified: 2026-11-30
---

# Install Agent Practice Diagramming for your agent

Install the plugin on Linux or macOS, or inside WSL 2 on Windows. Use mise for the pinned runtime, or install Java, Graphviz and fonts through your system package manager. The plugin already includes the PlantUML JAR.

## Prepare your shell

On Linux or macOS, use the same terminal environment for Git, your agent’s CLI and the renderer. Install and sign in to your agent’s CLI before installing the plugin.

On Windows, open PowerShell as Administrator to install Ubuntu under WSL. Restart Windows if prompted. Then check the WSL version and open Ubuntu. [Microsoft’s WSL install guide](https://learn.microsoft.com/en-us/windows/wsl/install)

```powershell
wsl --install -d Ubuntu
```

```powershell
wsl --list --verbose
wsl -d Ubuntu
```

The Ubuntu row should show version 2. If it shows version 1, run `wsl --set-version Ubuntu 2` in PowerShell before opening Ubuntu. Set up the Linux user when Ubuntu first starts. Install Git, the GitHub CLI, your agent and the renderer tools inside Ubuntu, then run the rest of the plugin steps there. Run `cd "$HOME"` in Ubuntu before cloning to keep the checkout in your Linux home directory. [WSL version commands](https://learn.microsoft.com/en-us/windows/wsl/basic-commands) · [WSL file storage guidance](https://learn.microsoft.com/en-us/windows/wsl/filesystems)

Install Git and the GitHub CLI if needed. On Ubuntu or Debian, run these commands in a root shell and then return to your normal user for the remaining steps. If your release lacks the `gh` package, use the GitHub CLI instructions for your distribution. [GitHub CLI packages for Linux](https://github.com/cli/cli/blob/trunk/docs/install_linux.md)

```sh
apt update
apt install git gh curl
```

On macOS, install Homebrew and follow its instructions to put `brew` on PATH. Then install Git and the GitHub CLI. [Homebrew installation](https://docs.brew.sh/Installation)

```sh
brew install git gh
```

Use your distribution’s package manager on other Linux systems. If you need a root shell for the package commands in WSL, open one from PowerShell with `wsl -d Ubuntu -u root`. Run `exit` when you finish and continue as your normal Linux user.

## Clone the private repository

Sign in with a GitHub account that can read the private repository. If you already have an authorized checkout, open its root and continue to the runtime setup. [GitHub CLI authentication](https://cli.github.com/manual/gh_auth_login) · [GitHub CLI clone](https://cli.github.com/manual/gh_repo_clone)

```sh
gh auth login --hostname github.com
gh repo clone sengine-team/agent-practice-diagramming
cd agent-practice-diagramming
```

## Choose your renderer tools

### Use mise

Use mise 2026.11.10 or newer. On Linux, including Ubuntu in WSL 2, the official installer puts mise in `$HOME/.local/bin`. Run the export in any shell that starts your agent, or add it to that shell’s startup file. [mise installation and PATH setup](https://mise.jdx.dev/installing-mise.html)

```sh
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"
command -v mise
mise --version
```

On macOS, you can install mise with Homebrew. [mise on Homebrew](https://formulae.brew.sh/formula/mise)

```sh
brew install mise
command -v mise
mise --version
```

From the checkout root, review both mise configuration files before you trust them. The checkout pins Just, Java and Graphviz. `mise exec` runs a command with those tools on PATH for that command. [mise trust](https://mise.jdx.dev/cli/trust.html) · [mise exec](https://mise.jdx.dev/cli/exec.html)

```sh
cat mise.toml plugin/skills/explain-with-plantuml/runtime/mise.toml
mise trust mise.toml
mise trust plugin/skills/explain-with-plantuml/runtime/mise.toml
mise install
mise exec -- just --version
```

Keep the `mise` executable on your agent’s PATH. The installed launcher can fetch the pinned Java and Graphviz versions on its first render if they are missing from the mise cache. The shipped examples render offline once the tools are cached.

### Use Java and Graphviz from system packages

Install Java 17 or newer, Graphviz and fonts such as DejaVu. The agent must be able to find `java` and `dot` on PATH. A separate PlantUML package is optional. [PlantUML setup](https://plantuml.com/starting) · [Graphviz downloads](https://graphviz.org/download/)

On Ubuntu 24.04 or newer or Debian 12 or newer, run these commands in a root shell. On Ubuntu 22.04, use `openjdk-17-jre-headless` in place of `default-jre-headless`. On other Linux distributions, use the equivalent packages. [Debian Java runtime](https://packages.debian.org/bookworm/default-jre-headless) · [Ubuntu OpenJDK packages](https://launchpad.net/ubuntu/+source/openjdk-17)

```sh
apt update
apt install default-jre-headless graphviz fonts-dejavu-core
```

On macOS, install the Homebrew packages and put the versioned Java executable on PATH. Keep that export in the shell that starts your agent. [Homebrew OpenJDK 21](https://formulae.brew.sh/formula/openjdk%4021) · [Homebrew Graphviz](https://formulae.brew.sh/formula/graphviz) · [Homebrew DejaVu fonts](https://formulae.brew.sh/cask/font-dejavu)

```sh
brew install openjdk@21 graphviz
brew install --cask font-dejavu
export PATH="$(brew --prefix openjdk@21)/bin:$PATH"
```

Return to your normal user shell on Linux. On either platform, check that the tools are available. If mise is also on PATH, export the system-tools flag before you render or launch your agent. The running agent must inherit the flag and PATH.

```sh
java -version
dot -V
export AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS=1
```

The shell installer also works with system tools. If you prefer the Just recipes, install Just through your package manager. On macOS, run `brew install just`. [Just installation](https://github.com/casey/just#installation)

## Check your first diagram

From the checkout root, copy the photo example to a temporary directory and render it with the bundled launcher. Run this in the shell you prepared for mise or system tools.

```sh
preview_dir=$(mktemp -d "${TMPDIR:-/tmp}/agent-practice-diagramming.XXXXXXXX")
cp examples/agent-conversation/photo-choice.puml "$preview_dir/"
plugin/skills/explain-with-plantuml/scripts/plantuml -failfast2 -tsvg "$preview_dir/photo-choice.puml"
test -s "$preview_dir/photo-choice.svg" && printf '%s\n' "$preview_dir/photo-choice.svg"
```

Open the SVG at the printed path. It should show that copying keeps the original photo and moving leaves it only in the destination. To check the launcher’s Graphviz connection, run `plugin/skills/explain-with-plantuml/scripts/plantuml -testdot`.

## Install the plugin

From the checkout root, run the shell installer for your agent. It uses the agent’s CLI on PATH and works with either renderer setup above. You can also use the corresponding Just recipe.

| Agent | Shell installer | With Just |
| --- | --- | --- |
| Claude Code | `sh install.sh claude` | `just install claude` |
| Codex | `sh install.sh codex` | `just install codex` |
| Grok | `sh install.sh grok` | `just install grok` |
| Antigravity | `sh install.sh agy` | `just install agy` |

If mise supplies Just, run the recipe through mise. For example, use `mise exec -- just install codex`.

### Direct commands without Just

To invoke the host CLI yourself, run the matching commands from the checkout root.

For Claude Code, install from the checkout’s marketplace.

```sh
claude plugin install agent-practice-diagramming --marketplace "$PWD"
```

For Codex, register the local marketplace and then add the plugin.

```sh
codex plugin marketplace add "$PWD" &&
codex plugin add agent-practice-diagramming@agent-practice-diagramming-local
```

If marketplace registration fails, the Codex installer returns that command’s exit status and skips the plugin add. Check the registration error first.

For Grok, install the plugin directory and grant it trust.

```sh
grok plugin install "$PWD/plugin" --trust
```

For Antigravity, use the command in the Just recipe.

```sh
agy plugin install "$PWD/plugin"
```

For other agents, follow the [instructions for using the skills directly](usage.md#use-the-skills-directly). After verifying the new installation, remove any previous registration for this plugin through your host’s plugin manager.

## Try all three skills

Start a fresh agent session from the same environment. For the file-based prompts, use a checkout where your agent can read the examples and where you can review edits.

- **Explain a choice.** “Use explain-with-plantuml to show what happens if I copy a photo to an album or move it there. Show both outcomes before changing any photos.” The reply should show the diagram and link to its editable source.
- **Illustrate a passage.** Follow the [practice exercise](usage.md#put-a-picture-beside-a-passage) to start with a text-only manual. Verify that the new image and source links open and that the alt text answers when the counts appear.
- **Survey a repository.** “Use scan-diagrams on this checkout. Suggest three places where diagrams would answer a reader’s question. Give the file, passage, question and diagram type for each.” Check that the suggestions point to specific passages.

## Render a diagram in native PowerShell

You can render the bundled JAR from a Windows checkout using native Java 17 or newer, Graphviz and installed fonts. Plugin installation and the POSIX skill launchers on Windows use WSL 2. If you need Java and Graphviz on Windows, use the installers or run these commands if WinGet is available. [OpenJDK on Windows](https://learn.microsoft.com/en-us/java/openjdk/install) · [Graphviz Windows downloads](https://graphviz.org/download/#windows)

```powershell
winget install --id Microsoft.OpenJDK.21 --exact
winget install --id Graphviz.Graphviz --exact
```

Put Windows `java.exe` and `dot.exe` on PATH and open a new PowerShell window. From the checkout root, render a temporary copy of the photo example.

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

## Fix a setup or render problem

- **GitHub cannot find the repository.** Run `gh auth status --hostname github.com` and check that the signed-in account can read the private repository.
- **mise is missing, too old, or refuses a config.** Run `command -v mise` and `mise --version` from the shell that starts your agent. If mise names an untrusted config, review that file and run `mise trust` with its path. The installed skill may have its own copy of the runtime config.
- **mise cannot install the pinned tools.** Check network access or use the system packages. If you switch back to mise later, run `unset AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS` in the shell that starts your agent.
- **Graphviz or text rendering fails.** From the checkout, run `plugin/skills/explain-with-plantuml/scripts/plantuml -testdot`. If you use system tools, check `java -version` and `dot -V`, and make sure you have installed fonts. If the checkout renders but the agent cannot render, check the agent’s PATH and system-tools flag.
- **The agent cannot find a skill.** Check that the plugin is enabled for that host and start a fresh session. On Windows, run the agent inside the same WSL 2 distribution where you installed the plugin.

## Add an optional plantuml command to PATH

If you want a standalone `plantuml` command with system tools, run the setup script below. It reuses a working `plantuml` on PATH or verifies and installs a copy of the bundled JAR. Linux needs `sha256sum` or `shasum` to verify the JAR. The default installation puts the launcher in `$HOME/.local/bin`. Set `PLANTUML_PREFIX` to an absolute directory before running setup to choose a different prefix, and add that prefix’s `bin` directory to PATH.

```sh
plugin/skills/explain-with-plantuml/scripts/setup-plantuml
export PATH="$HOME/.local/bin:$PATH"
plugin/skills/explain-with-plantuml/scripts/setup-plantuml --check
```

The check renders a C4 diagram. If a launcher in the chosen prefix fails the render, setup asks you to repair it or choose another prefix.
