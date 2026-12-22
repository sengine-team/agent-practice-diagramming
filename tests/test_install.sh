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
mkdir -p "$checkout/scripts/install" "$work/bin" "$work/home"
cp "$root/install.sh" "$checkout/install.sh"
cp "$root"/scripts/install/* "$checkout/scripts/install/"
cp -a "$root/.claude-plugin" "$root/.agents" "$root/plugin" "$checkout/"
jq_bin=$(mise -C "$root" -E dev which jq 2>/dev/null || command -v jq)
ln -s "$jq_bin" "$work/bin/jq"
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
list:--json:codex) if [ -s "$s/codex-on" ]; then printf '{"installed":%s,"available":[]}' "$plug"; else printf '{"installed":[],"available":%s}' "$plug"; fi ;;
list:--json:*) [ ! -s "$s/$n-on" ] && echo '[]' || printf '%s\n' "$plug" ;;
marketplace:add:*) printf '%s' "$last" >"$s/$n" ;; marketplace:remove:*) : >"$s/$n"; rm -f "$s/$n-on" ;;
install:*:grok) printf '%s\n' "$3" >>"$s/grok" ;;
uninstall:*:grok) awk 'NR>1' "$s/grok" >"$s/remaining"; mv "$s/remaining" "$s/grok" ;;
add:*:*|install:*:*) printf '%s\n' "$last" >"$s/$n-on" ;;
remove:*:*|uninstall:*:*) rm -f "$s/$n-on" ;;
validate:*:*) [ -d "$last" ] ;; update:*:*|marketplace:update:*) ;;
*) exit 1 ;;
esac
EOF
chmod +x "$work/bin/host"
for host in claude codex grok agy; do ln -s host "$work/bin/$host"; done
for t in perl mkdir cp ln mv rm mktemp cat awk; do ln -s "$(/bin/sh -c 'command -v "$1"' sh "$t")" "$work/bin/$t"; done
installer_shell=$(command -v "${TEST_SHELL:-/bin/sh}")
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
		"$installer_shell" "$checkout/install.sh" "$@" >"$work/out" 2>"$work/err" || status=$?
}
succeeds() {
	run "$@"
	[ "$status" -eq 0 ] || fail "$* exited $status: $(cat "$work/err")"
}
expect_call() {
	grep -Fxq "$1" "$work/state/log" || fail "missing call: $1"
}
reset
printf '%s' /old/claude >"$work/state/claude"
printf '%s' /old/codex >"$work/state/codex"
printf '/old/a\n/old/b\n/old/c\n' >"$work/state/grok"
succeeds --host all
current=$stage/current
[ "$(cat "$work/state/claude")" = "$current" ] || fail 'claude marketplace path was not replaced'
[ "$(cat "$work/state/codex")" = "$current" ] || fail 'codex marketplace path was not replaced'
[ "$(wc -l <"$work/state/grok")" -eq 1 ] || fail 'grok did not end with one entry'
[ "$(cat "$work/state/agy-on")" = "$current/plugin" ] || fail 'antigravity was not installed from the staged plugin'
grep -q 'claude plugin marketplace remove' "$work/state/log" || fail 'claude did not remove the old marketplace'
grep -q 'codex plugin marketplace add' "$work/state/log" || fail 'codex did not add the marketplace'
grep -q 'grok plugin uninstall' "$work/state/log" || fail 'grok did not uninstall the old entries'
[ -s "$work/state/codex-on" ] || fail 'available Codex plugin was never installed'
[ "$(cat "$work/state/grok")" = "$current/plugin" ] || fail 'Grok used the wrong source'
grep -Eq "^agy plugin validate --strict .*/tree/plugin$" "$work/state/log" || fail 'missing strict validation'
id=agent-practice-diagramming@agent-practice-diagramming-local
expect_call "claude plugin install $id --scope user"
expect_call "codex plugin add $id"
expect_call "grok plugin install $current/plugin --trust"
first=$(readlink "$current")
: >"$work/state/log"
succeeds --host all
grep -q 'claude plugin marketplace update' "$work/state/log" || fail 'rerun did not update the claude marketplace'
[ "$(wc -l <"$work/state/grok")" -eq 1 ] || fail 'rerun changed the grok entry count'
expect_call "claude plugin update $id --scope user"
if grep -Fq "codex plugin add " "$work/state/log"; then fail 'Codex added the installed plugin again'; fi
if grep -q 'marketplace add' "$work/state/log"; then
	fail 'rerun added a marketplace'
fi
[ "$(readlink "$current")" = "$first" ] || fail 'unchanged version was republished'
printf updated >"$checkout/plugin/new file"
succeeds --host none
[ "$(cat "$current/plugin/new file")" = updated ] || fail 'changed version was not activated'
[ ! -e "$stage/$first/plugin/new file" ] || fail 'previous version was overwritten'
published=$(readlink "$current")
printf invalid >"$checkout/plugin/new file"
printf '%s\n' 'agy plugin validate' >"$work/state/fail"
: >"$work/state/log"
run --host all
[ "$status" -eq 1 ] || fail 'validation failure was ignored'
[ "$(readlink "$current")" = "$published" ] || fail 'failed validation changed current'
if grep -Eq '^(claude|codex|grok) |^agy plugin install' "$work/state/log"; then fail 'registration preceded validation'; fi
rm "$work/state/fail"
succeeds --uninstall --host all
for entry in claude codex grok claude-on codex-on agy-on; do
	[ ! -s "$work/state/$entry" ] || fail "uninstall left $entry registered"
done
[ ! -e "$stage" ] || fail 'all-host uninstall kept the stage'
for host in codex grok agy; do rm "$work/bin/$host"; done
reset
succeeds --host auto
grep -q '^claude ' "$work/state/log" || fail 'auto did not call claude'
grep -q 'Skipped codex' "$work/out" || fail 'auto did not skip codex'
if grep -Eq '^(codex|grok|agy) ' "$work/state/log"; then
	fail 'auto called a host that is not on PATH'
fi
reset
run --host all
[ "$status" -eq 1 ] || fail "missing host exited $status"
[ ! -e "$stage" ] || fail 'missing host staged the plugin'
rm "$work/bin/claude"
run
[ "$status" -eq 1 ] && [ ! -e "$stage" ] || fail 'default selection accepted an empty PATH'
ln -s host "$work/bin/claude"
for host in codex grok agy; do ln -s host "$work/bin/$host"; done
reset
succeeds --host=codex,agy --host codex
[ -s "$work/state/codex-on" ] && [ -s "$work/state/agy-on" ] || fail 'explicit hosts were not installed'
if grep -Eq '^(claude|grok) ' "$work/state/log"; then fail 'unexpected explicit host'; fi
for bad in 'codex,' ',agy' 'claude,,grok' 'auto,agy' '*'; do
	run --host "$bad"
	[ "$status" -eq 2 ] || fail "accepted malformed list $bad"
done
reset
succeeds --host none
[ ! -s "$work/state/log" ] || fail '--host none called a host'
[ -f "$current/plugin/.antigravity-plugin/plugin.json" ] || fail '--host none did not stage the plugin'
HOME=$work/home XDG_DATA_HOME=$work/data "$real_agy" plugin validate --strict "$current/plugin" >"$work/out" 2>"$work/err" || fail "agy validate failed: $(cat "$work/err" "$work/out")"
reset
succeeds --dry-run --host all --check-renderer --install-plantuml
[ ! -e "$stage" ] || fail 'dry-run staged the plugin'
[ ! -s "$work/state/log" ] || fail 'dry-run called a host'
grep -q 'dry-run: stage' "$work/out" || fail 'dry-run omitted the stage plan'
grep -q -- '--check-bundled' "$work/out" || fail 'dry-run omitted the bundled renderer check'
grep -q 'setup-plantuml$' "$work/out" || fail 'dry-run omitted PlantUML setup'
succeeds --host claude
printf '%s\n' 'claude plugin update' >"$work/state/fail"
: >"$work/state/log"
succeeds --host claude
expect_call "claude plugin update $id --scope user"
expect_call "claude plugin install $id --scope user"
rm "$work/state/fail"
succeeds --uninstall --host claude
expect_call "claude plugin uninstall $id --scope user"
[ ! -s "$work/state/claude-on" ] || fail 'Claude plugin still listed'
[ ! -s "$work/state/claude" ] || fail 'claude uninstall left a marketplace path'
[ -d "$stage" ] || fail 'claude uninstall removed the staged copy'
[ "$(cat "$work/data/keep-me")" = kept ] || fail 'claude uninstall removed an unrelated file'
succeeds --uninstall --host none
[ ! -e "$stage" ] || fail 'stage uninstall left the staged copy'
[ "$(cat "$work/data/keep-me")" = kept ] || fail 'stage uninstall removed an unrelated file'
run --bogus
[ "$status" -eq 2 ] || fail "bad flag exited $status"
grep -q 'Usage:' "$work/err" || fail 'bad flag did not print usage'
run --uninstall --install-plantuml
[ "$status" -eq 2 ] || fail "conflicting flags exited $status"
reset
succeeds claude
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
rm "$work/bin/perl"
run --host none
[ "$status" -eq 1 ] && [ ! -e "$stage" ] || fail 'missing Perl was not caught before staging'
ln -s "$(command -v perl)" "$work/bin/perl"
mkdir -p "$stage"
ln -s "$work/home" "$stage/versions"
run --host none
[ "$status" -eq 1 ] || fail 'followed a versions symlink'
[ ! -e "$current" ] || fail 'published through a versions symlink'
reset
setup=$checkout/plugin/skills/explain-with-plantuml/scripts/setup-plantuml
cat >"$setup" <<'EOF'
#!/bin/sh
printf 'renderer %s\n' "${1:-install}" >>"$INSTALL_STATE/log"
EOF
succeeds --check-renderer --install-plantuml --host agy
[ "$(head -1 "$work/state/log")" = 'renderer --check-bundled' ] || fail 'renderer check ran out of order'
[ "$(tail -1 "$work/state/log")" = 'renderer install' ] || fail 'renderer setup ran out of order'
reset
HOME=$work/home XDG_DATA_HOME=$work/data "$just_bin" --justfile "$root/justfile" --working-directory "$root" install -- --dry-run --host none >"$work/out"
grep -q 'dry-run: stage' "$work/out" || fail 'just install did not print the stage plan'
[ ! -e "$work/data/agent-practices" ] || fail 'just install created the data directory'
