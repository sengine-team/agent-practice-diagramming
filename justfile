# agent-practice-diagramming task runner. `just` lists the recipes; `just ci` is the full gate.
set shell := ["sh", "-eu", "-c"]
set dotenv-filename := ".env.just"
set positional-arguments

# List available recipes.
default:
    @just --list --unsorted

# Install this checkout. Arguments go to ./install.sh. Put flags after -- so Just keeps them.
install *args:
    @sh install.sh "$@"

# Reuse a working PlantUML or install the verified jar for this user.
setup-plantuml *args:
    @plugin/skills/explain-with-plantuml/scripts/setup-plantuml "$@"

# Wait for host CPU before heavy recipes. Skip when wait-for-cpu is not installed.
_wait-cpu:
    @if command -v wait-for-cpu >/dev/null 2>&1; then wait-for-cpu; fi

# Run the shell tests. Pass ShellSpec options or test paths to select cases.
test *args: _wait-cpu
    #!/bin/sh
    set -eu
    if [ "${1-}" = --filter ]; then
        [ "$#" -ge 2 ] || { echo 'Expected a test name after --filter.' >&2; exit 2; }
        pattern=$2
        shift 2
        set -- --example "*$pattern*" "$@"
    fi
    exec scripts/with-build-scratch "${SHELLSPEC:-shellspec}" --jobs "${SHELLSPEC_JOBS:-4}" --shell "${TEST_SHELL:-sh}" "$@"

# Audit tests for structural smells and speed hazards.
test-audit *args:
    #!/bin/sh
    set -eu
    command -v audit-tests >/dev/null 2>&1 || {
        printf '%s\n' 'audit-tests not found on PATH; install agent-practice-builds' >&2
        exit 1
    }
    if [ "$#" -eq 0 ]; then set -- tests; fi
    exec audit-tests "$@"

# Check POSIX shell syntax, formatting and static diagnostics.
lint:
    shfmt -ln posix -d install.sh scripts/clean-build-scratch scripts/copy-build-scratch-env scripts/with-build-scratch scripts/install/*.sh plugin/skills/explain-with-plantuml/scripts/* tests/*.sh
    shellcheck -s sh install.sh scripts/clean-build-scratch scripts/copy-build-scratch-env scripts/with-build-scratch scripts/install/*.sh plugin/skills/explain-with-plantuml/scripts/* tests/*.sh

# Check justfile and TOML formatting.
format-check-config: format-check-just-config format-check-toml-config

# Lint Markdown, TOML and YAML.
lint-config: lint-md-config lint-toml-config lint-yaml-config

format-check-just-config:
    #!/bin/sh
    set -euf
    IFS='
    '
    set -- $(git -c core.quotepath=off ls-files -- '*justfile' '*Justfile' '*.just')
    [ "$#" -gt 0 ] || { echo "no justfiles; skipping"; exit 0; }
    for f in "$@"; do just --unstable --fmt --check --justfile "$f"; done

format-check-toml-config:
    #!/bin/sh
    set -euf
    IFS='
    '
    set -- $(git -c core.quotepath=off ls-files -- '*.toml')
    [ "$#" -gt 0 ] || { echo "no TOML files; skipping"; exit 0; }
    command -v taplo >/dev/null || { echo "install taplo" >&2; exit 1; }
    taplo fmt --check "$@"

lint-toml-config:
    #!/bin/sh
    set -euf
    IFS='
    '
    set -- $(git -c core.quotepath=off ls-files -- '*.toml')
    [ "$#" -gt 0 ] || { echo "no TOML files; skipping"; exit 0; }
    command -v taplo >/dev/null || { echo "install taplo" >&2; exit 1; }
    taplo lint "$@"

lint-md-config:
    #!/bin/sh
    set -euf
    IFS='
    '
    set -- $(git -c core.quotepath=off ls-files -- '*.md')
    [ "$#" -gt 0 ] || { echo "no Markdown files; skipping"; exit 0; }
    command -v markdownlint-cli2 >/dev/null || { echo "install markdownlint-cli2" >&2; exit 1; }
    markdownlint-cli2 "$@"

lint-yaml-config:
    #!/bin/sh
    set -euf
    IFS='
    '
    set -- $(git -c core.quotepath=off ls-files -- '*.yml' '*.yaml')
    [ "$#" -gt 0 ] || { echo "no YAML files; skipping"; exit 0; }
    command -v yamllint >/dev/null || { echo "install yamllint" >&2; exit 1; }
    yamllint --strict "$@"

# Check the documentation graph.
docs:
    agent-practice-docs check --strict

# Compare source growth against the recorded baseline.
sprawl *args:
    @agent-practice-sprawl check --no-update "$@"

# Run read-only Sprawl audit against per-language base standards and integration-point complexity.
sprawl-audit *args:
    @agent-practice-sprawl audit "$@"

# Time `just ci` against its recorded wall-time budget. Runs the full CI 6 times, so never call it from ci.
sprawl-perf *args:
    @agent-practice-sprawl perf --no-update "$@"

# Run all repository checks.
check: _wait-cpu format-check-config lint lint-config test docs sprawl

# Full CI gate.
ci: _wait-cpu check

# Remove completed agent-practice-diagramming runs from the configured scratch directory.
clean:
    @scripts/clean-build-scratch agent-practice-diagramming

# Copy .env.just into each new git worktree of this checkout (idempotent).
install-worktree-hook:
    #!/bin/sh
    set -eu
    cmd='m=$(git worktree list --porcelain | sed -n "1s/^worktree //p"); f="$m/scripts/copy-build-scratch-env"; test ! -f "$f" || sh "$f"'
    git config --local hook.build-scratch-env.command "$cmd"
    git config --local --replace-all hook.build-scratch-env.event post-checkout
