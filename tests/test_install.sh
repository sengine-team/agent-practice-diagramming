#!/bin/sh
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
mkdir -p "$checkout/scripts/install"
cp "$root"/scripts/install/*.sh "$checkout/scripts/install/"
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
[ "$(cat "$work/state/claude")" = "$current" ] || fail 'claude marketplace path was not replaced'
[ "$(cat "$work/state/codex")" = "$current" ] || fail 'codex marketplace path was not replaced'
[ "$(wc -l <"$work/state/grok")" -eq 1 ] || fail 'grok did not end with one entry'
[ "$(cat "$work/state/agy-on")" = "$current/plugin" ] || fail 'antigravity was not installed from the staged plugin'
grep -q 'claude plugin marketplace remove' "$work/state/log" || fail 'claude did not remove the old marketplace'
grep -q 'codex plugin marketplace add' "$work/state/log" || fail 'codex did not add the marketplace'
grep -q 'grok plugin uninstall' "$work/state/log" || fail 'grok did not uninstall the old entries'
: >"$work/state/log"
run --host all || fail "rerun failed: $(cat "$work/err")"
grep -q 'claude plugin marketplace update' "$work/state/log" || fail 'rerun did not update the claude marketplace'
[ "$(wc -l <"$work/state/grok")" -eq 1 ] || fail 'rerun changed the grok entry count'
if grep -q 'marketplace add' "$work/state/log"; then
	fail 'rerun added a marketplace'
fi
for host in codex grok agy; do rm "$work/bin/$host"; done
reset
run --host auto || fail "auto failed: $(cat "$work/err")"
grep -q '^claude ' "$work/state/log" || fail 'auto did not call claude'
grep -q 'Skipped codex' "$work/out" || fail 'auto did not skip codex'
if grep -Eq '^(codex|grok|agy) ' "$work/state/log"; then
	fail 'auto called a host that is not on PATH'
fi
reset
run --host all
[ "$status" -eq 1 ] || fail "missing host exited $status"
[ ! -e "$stage" ] || fail 'missing host staged the plugin'
for host in codex grok agy; do ln -s host "$work/bin/$host"; done
reset
run --host none || fail "--host none failed: $(cat "$work/err")"
[ ! -s "$work/state/log" ] || fail '--host none called a host'
[ -f "$current/plugin/.antigravity-plugin/plugin.json" ] || fail '--host none did not stage the plugin'
"$real_agy" plugin validate --strict "$current/plugin" >"$work/out" 2>"$work/err" || fail "agy validate failed: $(cat "$work/err" "$work/out")"
reset
run --dry-run --host all --check-renderer --install-plantuml || fail "dry-run failed: $(cat "$work/err")"
[ ! -e "$stage" ] || fail 'dry-run staged the plugin'
[ ! -s "$work/state/log" ] || fail 'dry-run called a host'
grep -q 'dry-run: stage' "$work/out" || fail 'dry-run omitted the stage plan'
grep -q -- '--check-bundled' "$work/out" || fail 'dry-run omitted the bundled renderer check'
grep -q 'setup-plantuml' "$work/out" || fail 'dry-run omitted PlantUML setup'
run --host claude || fail 'claude install failed'
run --uninstall --host claude || fail 'claude uninstall failed'
[ ! -s "$work/state/claude" ] || fail 'claude uninstall left a marketplace path'
[ -d "$stage" ] || fail 'claude uninstall removed the staged copy'
[ "$(cat "$work/data/keep-me")" = kept ] || fail 'claude uninstall removed an unrelated file'
run --uninstall --host none || fail 'stage uninstall failed'
[ ! -e "$stage" ] || fail 'stage uninstall left the staged copy'
[ "$(cat "$work/data/keep-me")" = kept ] || fail 'stage uninstall removed an unrelated file'
run --bogus
[ "$status" -eq 2 ] || fail "bad flag exited $status"
grep -q 'Usage:' "$work/err" || fail 'bad flag did not print usage'
run --uninstall --install-plantuml
[ "$status" -eq 2 ] || fail "conflicting flags exited $status"
reset
run claude || fail 'positional host failed'
grep -q 'positional host is deprecated' "$work/err" || fail 'positional host was not marked deprecated'
reset
printf '%s\n' 'codex plugin marketplace add' >"$work/state/fail"
run --host codex
[ "$status" -eq 1 ] || fail "failed Codex add exited $status"
grep -q 'codex plugin marketplace add' "$work/state/log" || fail 'failed Codex add was not attempted'
if grep -q 'codex plugin add ' "$work/state/log"; then
	fail 'Codex plugin add ran after marketplace add failed'
fi
reset
HOME=$work/home XDG_DATA_HOME=$work/data "$just_bin" --justfile "$root/justfile" --working-directory "$root" install -- --dry-run --host none >"$work/out"
grep -q 'dry-run: stage' "$work/out" || fail 'just install did not print the stage plan'
[ ! -e "$work/data/agent-practices" ] || fail 'just install created the data directory'
