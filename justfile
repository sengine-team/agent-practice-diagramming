# diagramming task runner. `just` lists the recipes; `just ci` is the full gate.
set shell := ["bash", "-euo", "pipefail", "-c"]
set dotenv-filename := ".env.just"
set positional-arguments

# List available recipes.
default:
    @just --list --unsorted

# Install this checkout for one native host.
install agent:
    #!/usr/bin/env bash
    set -euo pipefail
    case "$1" in
        claude) claude plugin install diagramming --marketplace "$PWD" ;;
        codex)
            codex plugin marketplace add "$PWD"
            codex plugin add diagramming@diagramming-local
            ;;
        grok) grok plugin install "$PWD/plugin" --trust ;;
        agy) agy plugin install "$PWD/plugin" ;;
        *) echo 'Choose claude, codex, grok or agy.' >&2; exit 2 ;;
    esac

# Render diagrams and exercise package and scratch behavior with Bats.
test *ARGS="tests":
    @scripts/with-build-scratch "${BATS:-bats}" "$@"

# Check shell formatting and static diagnostics.
lint:
    shfmt -d scripts tests/*.bats
    shellcheck -s bash scripts/* tests/*.bats

# Check the documentation graph.
docs:
    docgraph check --strict

# Compare source growth against the recorded baseline.
sprawl *ARGS:
    @sprawl check --no-update "$@"

# Run all repository checks.
check: lint test docs sprawl

# Full CI gate.
ci: check

# Remove completed diagramming runs from the configured scratch directory.
clean:
    @scripts/clean-build-scratch
