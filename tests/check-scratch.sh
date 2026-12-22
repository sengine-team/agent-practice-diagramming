#!/bin/sh
set -eu
work=$(mktemp -d "${TMPDIR:-/tmp}/scratch-test.XXXXXXXX")
trap 'rm -rf "$work"' 0
# Exercise a noncanonical path even when TMPDIR has no symlinks or trailing slash.
BUILD_SCRATCH_ROOT="$work/./scratch root"
export BUILD_SCRATCH_ROOT
mkdir "$BUILD_SCRATCH_ROOT" "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.keep" "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.other"
echo other >"$BUILD_SCRATCH_ROOT/agent-practice-diagramming.other/.build-scratch-project"
ln -s "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.keep" "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.link"
finished=$(scripts/with-build-scratch printenv TMPDIR)
export finished
scripts/with-build-scratch sh -eu <<'OUTER'
outer_run=$TMPDIR
export outer_run
scripts/with-build-scratch sh -eu <<'INNER'
[ "$TMPDIR" != "$outer_run" ]
physical_root=$(CDPATH='' cd "$BUILD_SCRATCH_ROOT" && pwd -P)
case $TMPDIR in "$physical_root"/agent-practice-diagramming.*) ;; *) exit 1;; esac
just clean
[ ! -e "$finished" ]
INNER
OUTER
if scripts/with-build-scratch sh -c 'exit 17'; then exit 1; else [ "$?" -eq 17 ]; fi
just clean
just clean
set -- "$BUILD_SCRATCH_ROOT"/agent-practice-diagramming.*
[ "$#" -eq 3 ]
[ -d "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.other" ]
[ -d "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.keep" ]
[ -L "$BUILD_SCRATCH_ROOT/agent-practice-diagramming.link" ]
macos_bin=$work/macos-bin
mismatch_bin=$work/mismatch-bin
mkdir "$macos_bin" "$mismatch_bin"
cat >"$macos_bin/test" <<'MAC_TEST'
#!/bin/sh
[ "$1" = /dev/fd/9 ] && exit 1
[ -x /bin/test ] && exec /bin/test "$@"
exec /usr/bin/test "$@"
MAC_TEST
cat >"$macos_bin/rm" <<'MAC_RM'
#!/bin/sh
n=$#
while [ "$n" -gt 0 ]; do
	a=$1; shift; n=$((n - 1))
	case $a in
	--) set -- "$@" -- ;;
	--*) printf 'rm: illegal option -- -\n' >&2; exit 1 ;;
	-x)
		if /bin/rm --version >/dev/null 2>&1; then
			set -- "$@" --one-file-system
		else
			set -- "$@" -x
		fi
		;;
	*) set -- "$@" "$a" ;;
	esac
done
exec /bin/rm "$@"
MAC_RM
chmod +x "$macos_bin/test" "$macos_bin/rm"
macos_idle=$(PATH="$macos_bin:$PATH" scripts/with-build-scratch printenv TMPDIR)
PATH="$macos_bin:$PATH" just clean
[ ! -e "$macos_idle" ]
cp "$macos_bin/test" "$mismatch_bin/"
printf '%s\n' '#!/bin/sh' 'exit 1' >"$mismatch_bin/python3"
chmod +x "$mismatch_bin/python3"
mismatch_idle=$(PATH="$mismatch_bin:$PATH" scripts/with-build-scratch printenv TMPDIR)
PATH="$mismatch_bin:$PATH" just clean
[ -d "$mismatch_idle" ]
