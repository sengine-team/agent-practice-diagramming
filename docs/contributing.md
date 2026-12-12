---
kind: guide
status: active
last_verified: 2026-12-01
---

# Check changes to Agent Practice Diagramming

Run the repository checks from the checkout root. The recipes and tests use POSIX `sh`. First [set up and trust mise](install.md#use-mise) as the installation guide describes. Then install the development tools and run the behavioral checks.

```sh
mise -E dev install
mise -E dev exec -- just test
mise -E dev exec -- just lint
```

The development profile includes ShellSpec, jq, xmllint, rsvg-convert, shfmt, and ShellCheck. It also supplies Taplo, markdownlint-cli2, and yamllint for the full check. The tests cover example rendering, marketplace manifests, shell installation, renderer setup, and scratch cleanup. To focus a test, use `mise -E dev exec -- just test --filter 'scratch cleanup'`.

## Run the full check

Put `agent-practice-docs` and `agent-practice-sprawl` on PATH. This checkout uses `agent-practice-docs.toml` and `agent-practice-sprawl.toml`. [Agent Practice Docs](https://github.com/sengine-team/agent-practice-docs) · [Agent Practice Sprawl](https://github.com/sengine-team/agent-practice-sprawl)

```sh
mise -E dev exec -- just ci
```

`just ci` and `just check` both run configuration formatting, shell and configuration lint, tests, the strict Agent Practice Docs check, and Agent Practice Sprawl. Sprawl runs in enforce mode and compares the checkout with the committed baseline without updating it.

Module budgets change only with owner approval. The [tests budget plan](plans/2026-12-02-tests-budget.md) records the latest one. For related recipe and scratch conventions, see the [Agent Practice Builds manual](https://github.com/sengine-team/agent-practice-builds/blob/main/docs/manual.md).

## Put temporary test files on another disk

Tests use the normal temporary directory by default. To use an existing writable directory on another disk, set `BUILD_SCRATCH_ROOT` in an ignored `.env.just`. Each run holds a lock on its own directory.

`just clean` removes marked, completed runs for this project. With no scratch setting, it has nothing to remove. The scripts started as copies from Agent Practice Builds. Each run holds a `flock` lock on its directory, and cleanup skips any run whose lock is busy or whose marker names another project. Cleanup confirms the open directory first. On macOS, `test -ef` cannot see that directory through `/dev/fd`, so cleanup uses `python3` for the same check. GNU `rm --one-file-system` and BSD `rm -x` keep removal on one filesystem.

See the [repository instructions](../AGENTS.md), [writing style](process/writing-style.md), and [issue guide](issues/README.md) before changing indexed docs or opening an issue.
