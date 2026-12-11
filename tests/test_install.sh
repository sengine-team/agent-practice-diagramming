#!/bin/sh
# shellcheck disable=SC2015
set -eu
root=$(CDPATH='' cd -P "$(dirname "$0")/.." && pwd -P)
fail() {
	printf 'test_install: %s\n' "$1" >&2
	exit 1
}
work=$(mktemp -d "${TMPDIR:-/tmp}/diagramming-install.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
checkout="$work/checkout with spaces"
mkdir -p "$checkout" "$work/bin" "$work/home"
cp "$root/install.sh" "$checkout/install.sh"
cp -a "$root/.claude-plugin" "$root/.agents" "$root/plugin" "$checkout/"
ln -s "$(find "$HOME/.local/share/mise/installs/conda-jq" -path '*/bin/jq' -type f -print -quit)" "$work/bin/jq"
real_agy=$(command -v agy)
just_bin=$(command -v just)
cat >"$work/bin/host" <<'EOF'
#!/bin/sh
set -eu
n=${0##*/}; s=$INSTALL_STATE; printf '%s\n' "$n $*" >>"$s/log"; w=$(cat "$s/fail" 2>/dev/null || true); c="$n $*"; [ -z "$w" ] || [ "${c#"$w"}" = "$c" ] || exit 17
last=; for a do last=$a; done
plug='[{"id":"agent-practice-diagramming@agent-practice-diagramming-local","name":"agent-practice-diagramming","marketplace":"agent-practice-diagramming-local"}]'
case $2:${3-}:$n in
marketplace:list:claude) [ ! -s "$s/claude" ] && echo '[]' || printf '[{"name":"agent-practice-diagramming-local","path":"%s"}]\n' "$(cat "$s/claude")" ;;
marketplace:list:codex) [ ! -s "$s/codex" ] && echo '{"marketplaces":[]}' || printf '{"marketplaces":[{"name":"agent-practice-diagramming-local","root":"%s"}]}\n' "$(cat "$s/codex")" ;;
list:--json:grok) [ ! -s "$s/grok" ] && echo '[]' || awk 'BEGIN{printf"["}NF{printf"%s{\"name\":\"agent-practice-diagramming\",\"source\":\"%s\"}",sep,$0;sep=","}END{print"]"}' "$s/grok" ;;
list:--json:*) [ ! -s "$s/$n-on" ] && echo '[]' || printf '%s\n' "$plug" ;;
marketplace:add:*) printf '%s' "$last" >"$s/$n" ;; marketplace:remove:*) : >"$s/$n"; rm -f "$s/$n-on" ;;
install:*:grok) printf '%s\n' "$3" >>"$s/grok" ;;
uninstall:*:grok) : >"$s/grok" ;;
add:*:*|install:*:*) printf '%s\n' "$last" >"$s/$n-on" ;;
remove:*:*|uninstall:*:*) rm -f "$s/$n-on" ;;
validate:*:*) [ -d "$last" ] ;; update:*:*|marketplace:update:*) ;;
*) exit 1 ;;
esac
EOF
chmod +x "$work/bin/host"
for host in claude codex grok agy; do ln -s host "$work/bin/$host"; done
for t in mkdir cp find sort sha256sum ln mv rm mktemp cat awk; do ln -s "$(command -v "$t")" "$work/bin/$t"; done
stage=$work/data/agent-practices/agent-practice-diagramming
reset() {
	rm -rf "$work/data" "$work/state"
	mkdir -p "$work/data" "$work/state"
	printf kept >"$work/data/keep-me"
	: >"$work/state/log"
}
run() {
	status=0
	INSTALL_STATE=$work/state HOME=$work/home XDG_DATA_HOME=$work/data PATH="$work/bin" \
		/usr/bin/sh "$checkout/install.sh" "$@" >"$work/out" 2>"$work/err" || status=$?
}
reset
printf '%s' /old/claude >"$work/state/claude"
printf '%s' /old/codex >"$work/state/codex"
printf '/old/a\n/old/b\n/old/c\n' >"$work/state/grok"
run --host all || fail "install failed: $(cat "$work/err")"
current=$stage/current
[ "$(cat "$work/state/claude")" = "$current" ] && [ "$(cat "$work/state/codex")" = "$current" ] && [ "$(wc -l <"$work/state/grok")" -eq 1 ] && [ "$(cat "$work/state/agy-on")" = "$current/plugin" ] && grep -q 'claude plugin marketplace remove' "$work/state/log" && grep -q 'codex plugin marketplace add' "$work/state/log" && grep -q 'grok plugin uninstall' "$work/state/log" || fail 'first install did not replace the old paths'
: >"$work/state/log"
run --host all || fail "rerun failed: $(cat "$work/err")"
grep -q 'claude plugin marketplace update' "$work/state/log" && [ "$(wc -l <"$work/state/grok")" -eq 1 ] && ! grep -q 'marketplace add' "$work/state/log" || fail 'rerun was not idempotent'
for host in codex grok agy; do rm "$work/bin/$host"; done
reset
run --host auto || fail "auto failed: $(cat "$work/err")"
grep -q '^claude ' "$work/state/log" && grep -q 'Skipped codex' "$work/out" && ! grep -Eq '^(codex|grok|agy) ' "$work/state/log" || fail 'auto did not install only Claude'
reset
run --host all
[ "$status" -eq 1 ] && [ ! -e "$stage" ] || fail "missing host exited $status"
for host in codex grok agy; do ln -s host "$work/bin/$host"; done
reset
run --host none || fail "--host none failed: $(cat "$work/err")"
[ ! -s "$work/state/log" ] && [ -f "$current/plugin/.antigravity-plugin/plugin.json" ] || fail '--host none did not stage only'
"$real_agy" plugin validate --strict "$current/plugin" >"$work/out" 2>"$work/err" || fail "agy validate failed: $(cat "$work/err" "$work/out")"
reset
run --dry-run --host all --check-renderer --install-plantuml || fail "dry-run failed: $(cat "$work/err")"
[ ! -e "$stage" ] && [ ! -s "$work/state/log" ] && grep -q 'dry-run: stage' "$work/out" && grep -q -- '--check-bundled' "$work/out" && grep -q 'setup-plantuml' "$work/out" || fail 'dry-run changed state or skipped a plan line'
run --host claude || fail 'claude install failed'
run --uninstall --host claude || fail 'claude uninstall failed'
[ ! -s "$work/state/claude" ] && [ -d "$stage" ] && [ "$(cat "$work/data/keep-me")" = kept ] || fail 'claude uninstall was not limited to Claude'
run --uninstall --host none || fail 'stage uninstall failed'
[ ! -e "$stage" ] && [ "$(cat "$work/data/keep-me")" = kept ] || fail 'stage removal was not limited to the stage'
run --bogus
[ "$status" -eq 2 ] && grep -q 'Usage:' "$work/err" || fail "bad flag exited $status"
run --uninstall --install-plantuml
[ "$status" -eq 2 ] || fail "conflicting flags exited $status"
reset
run claude || fail 'positional host failed'
grep -q 'positional host is deprecated' "$work/err" || fail 'positional host was not marked deprecated'
reset
printf '%s\n' 'codex plugin marketplace add' >"$work/state/fail"
run --host codex
[ "$status" -eq 1 ] && grep -q 'codex plugin marketplace add' "$work/state/log" && ! grep -q 'codex plugin add ' "$work/state/log" || fail "failed Codex add exited $status"
reset
HOME=$work/home XDG_DATA_HOME=$work/data "$just_bin" --justfile "$root/justfile" --working-directory "$root" install -- --dry-run --host none >"$work/out"
grep -q 'dry-run: stage' "$work/out" && [ ! -e "$work/data/agent-practices" ] || fail 'just install did not delegate a dry run'
