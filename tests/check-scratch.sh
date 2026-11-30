#!/bin/sh
set -eu
work=$(mktemp -d "${TMPDIR:-/tmp}/scratch-test.XXXXXXXX")
trap 'rm -rf "$work"' 0
BUILD_SCRATCH_ROOT="$work/scratch root"
export BUILD_SCRATCH_ROOT
mkdir "$BUILD_SCRATCH_ROOT" "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.keep"
ln -s "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.keep" "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.link"
finished=$(scripts/with-build-scratch printenv TMPDIR)
export finished
scripts/with-build-scratch sh -eu <<'OUTER'
outer_run=$TMPDIR
export outer_run
scripts/with-build-scratch sh -eu <<'INNER'
[ "$TMPDIR" != "$outer_run" ]
case $TMPDIR in "$BUILD_SCRATCH_ROOT"/agent-practice-diagramming.*) ;; *) exit 1;; esac
just clean
[ -f "$TMPDIR/.nobackup" ] && [ -f "$outer_run/.nobackup" ] || exit 1
[ ! -e "$finished" ]
INNER
OUTER
if scripts/with-build-scratch sh -c 'exit 17'; then exit 1; else [ "$?" -eq 17 ]; fi
just clean
just clean
set -- "$BUILD_SCRATCH_ROOT"/agent-practice-diagramming.*
[ "$#" -eq 2 ]
[ -d "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.keep" ]
[ -L "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.link" ]
