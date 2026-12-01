#!/bin/sh
set -eu

test_shell=$(command -v "${TEST_SHELL:-sh}")
work=$(mktemp -d "${TMPDIR:-/tmp}/diagramming-install.XXXXXXXX")
trap 'rm -rf "$work"' 0
checkout="$work/checkout with spaces"
mkdir "$checkout" "$work/bin"
cp install.sh "$checkout/"
checkout=$(cd "$checkout" && pwd -P)
export INSTALL_LOG="$work/calls"
export PATH="$work/bin:$PATH"
cat >"$work/bin/host" <<'EOF'
#!/bin/sh
set -eu
printf '%s\n' "${0##*/}" "$@" >>"$INSTALL_LOG"
exit "${HOST_STATUS:-0}"
EOF
chmod +x "$work/bin/host"
for host in claude codex grok agy; do
	ln -s host "$work/bin/$host"
done
cd "$work"
for host in claude codex grok agy; do
	: >"$INSTALL_LOG"
	"$test_shell" "$checkout/install.sh" "$host"
	case $host in
	claude) set -- claude plugin install agent-practice-diagramming --marketplace "$checkout" ;;
	codex) set -- codex plugin marketplace add "$checkout" codex plugin add agent-practice-diagramming@agent-practice-diagramming-local ;;
	grok) set -- grok plugin install "$checkout/plugin" --trust ;;
	agy) set -- agy plugin install "$checkout/plugin" ;;
	esac
	printf '%s\n' "$@" >"$work/expected"
	cmp "$work/expected" "$INSTALL_LOG"
done
: >"$INSTALL_LOG"
if HOST_STATUS=17 "$test_shell" "$checkout/install.sh" codex; then exit 1; else [ "$?" -eq 17 ]; fi
printf '%s\n' codex plugin marketplace add "$checkout" >"$work/expected"
cmp "$work/expected" "$INSTALL_LOG"
if "$test_shell" "$checkout/install.sh" invalid 2>"$work/error"; then exit 1; else [ "$?" -eq 2 ]; fi
grep -q 'Usage:' "$work/error"
