# agent-practice-diagramming task runner. `just` lists the recipes; `just ci` is the full gate.
set shell := ["sh", "-eu", "-c"]
set dotenv-filename := ".env.just"
set positional-arguments

# List available recipes.
default:
    @just --list --unsorted

# Install this checkout for one agent (claude, codex, grok, or agy).
install agent:
    @sh install.sh "$1"

# Reuse a working PlantUML or install the verified jar for this user.
setup-plantuml *ARGS:
    @plugin/skills/explain-with-plantuml/scripts/setup-plantuml "$@"

# Run the shell tests. Pass ShellSpec options or test paths to select cases.
test *ARGS:
    #!/bin/sh
    set -eu
    if [ "${1-}" = --filter ]; then
        [ "$#" -ge 2 ] || { echo 'Expected a test name after --filter.' >&2; exit 2; }
        pattern=$2
        shift 2
        set -- --example "*$pattern*" "$@"
    fi
    exec scripts/with-build-scratch "${SHELLSPEC:-shellspec}" --shell "${TEST_SHELL:-sh}" "$@"

# Check POSIX shell syntax, formatting and static diagnostics.
lint:
    shfmt -ln posix -d install.sh scripts/clean-build-scratch scripts/with-build-scratch plugin/skills/explain-with-plantuml/scripts/* tests/*.sh
    shellcheck -s sh install.sh scripts/clean-build-scratch scripts/with-build-scratch plugin/skills/explain-with-plantuml/scripts/* tests/*.sh
    perl -c scripts/lib/scratch-lock.pl

# Check the documentation graph.
docs:
    agent-practice-docs check --strict

# Compare source growth against the recorded baseline.
agent-practice-sprawl *ARGS:
    @agent-practice-sprawl check --no-update "$@"

# Run all repository checks.
check: lint test docs agent-practice-sprawl

# Full CI gate.
ci: check

# Remove completed agent-practice-diagramming runs from the configured scratch directory.
clean:
    @scripts/clean-build-scratch
