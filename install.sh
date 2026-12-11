#!/bin/sh
# Install Agent Practice Diagramming for the current user.
#
# Usage: ./install.sh [--host auto|all|claude|codex|grok|agy|none|<csv>]
#          [--dry-run] [--uninstall] [--check-renderer] [--install-plantuml]
#        ./install.sh {claude|codex|grok|agy}   (deprecated)
#
# Stages the plugin under $XDG_DATA_HOME/agent-practices/agent-practice-diagramming/
# and registers it with the selected agent CLIs. Default --host auto uses each
# of claude, codex, grok, and agy that is on PATH.
# Exit codes: 0 installed; 1 a step failed; 2 bad use.
set -eu

MARKETPLACE=agent-practice-diagramming-local
PLUGIN_NAME=agent-practice-diagramming
PLUGIN_ID=$PLUGIN_NAME@$MARKETPLACE

die() {
	printf 'install.sh: %s\n' "$*" >&2
	exit 1
}

usage() {
	printf '%s\n' \
		'Usage: ./install.sh [--host auto|all|claude|codex|grok|agy|none|<csv>] [--dry-run] [--uninstall] [--check-renderer] [--install-plantuml]' \
		'       ./install.sh {claude|codex|grok|agy}   (deprecated)'
}

usage_fail() {
	usage >&2
	exit 2
}

host_mode=
hosts=
dry_run=0
do_uninstall=0
check_renderer=0
install_plantuml=0

add_host() {
	case $1 in
	auto | all | none)
		[ -z "$host_mode" ] || usage_fail
		host_mode=$1
		hosts=
		;;
	claude | codex | grok | agy)
		[ -z "$host_mode" ] || [ "$host_mode" = explicit ] || usage_fail
		host_mode=explicit
		case " $hosts " in
		*" $1 "*) ;;
		*) hosts="$hosts $1" ;;
		esac
		;;
	*) usage_fail ;;
	esac
}

add_host_list() {
	old_ifs=$IFS
	IFS=,
	# shellcheck disable=SC2086
	set -- $1
	IFS=$old_ifs
	[ "$#" -gt 0 ] || usage_fail
	for token; do
		[ -n "$token" ] || usage_fail
		add_host "$token"
	done
}

while [ "$#" -gt 0 ]; do
	case $1 in
	-h | --help)
		usage
		exit 0
		;;
	--dry-run) dry_run=1 ;;
	--uninstall) do_uninstall=1 ;;
	--check-renderer) check_renderer=1 ;;
	--install-plantuml) install_plantuml=1 ;;
	--host)
		[ "$#" -ge 2 ] || usage_fail
		shift
		add_host_list "$1"
		;;
	--host=*)
		add_host_list "${1#--host=}"
		;;
	--) ;;
	claude | codex | grok | agy)
		[ -z "$host_mode" ] || usage_fail
		host_mode=explicit
		hosts=" $1"
		printf 'install.sh: positional host is deprecated; use --host %s\n' "$1" >&2
		;;
	*) usage_fail ;;
	esac
	shift
done

[ "$do_uninstall" -eq 0 ] || [ "$install_plantuml" -eq 0 ] || usage_fail
[ -n "$host_mode" ] || host_mode=auto

case $0 in
*/*) checkout=${0%/*} ;;
*) checkout=. ;;
esac
checkout=$(CDPATH='' cd -P "$checkout" && pwd -P) || die 'cannot find the checkout'
cd "$checkout"

data=${XDG_DATA_HOME:-$HOME/.local/share}
stage=$data/agent-practices/agent-practice-diagramming
stage_current=$stage/current
plugin_dir=$stage_current/plugin
setup=$checkout/plugin/skills/explain-with-plantuml/scripts/setup-plantuml
work=

cleanup() {
	if [ -n "${work-}" ] && [ -d "$work" ]; then
		rm -rf "$work"
	fi
}
trap cleanup EXIT
trap 'cleanup; exit 1' HUP INT TERM

selected=
case $host_mode in
auto)
	for candidate in claude codex grok agy; do
		if command -v "$candidate" >/dev/null 2>&1; then
			selected="$selected $candidate"
		else
			printf 'Skipped %s: %s is not on PATH.\n' "$candidate" "$candidate"
		fi
	done
	selected=${selected# }
	[ -n "$selected" ] || die 'no supported agent CLI is on PATH. Install claude, codex, grok, or agy, or pass --host none.'
	;;
all)
	selected='claude codex grok agy'
	for candidate in claude codex grok agy; do
		command -v "$candidate" >/dev/null 2>&1 || die "$candidate is not on PATH"
	done
	;;
none) selected= ;;
explicit)
	selected=${hosts# }
	# shellcheck disable=SC2086
	for candidate in $selected; do
		command -v "$candidate" >/dev/null 2>&1 || die "$candidate is not on PATH"
	done
	;;
*) usage_fail ;;
esac

must() {
	"$@" || die "command failed ($?): $*"
}

capture() {
	captured=$("$@") || die "command failed ($?): $*"
}

read_market_path() {
	market_path=$(printf '%s\n' "$captured" | jq -r --arg n "$MARKETPLACE" \
		'[ .. | objects | select(.name? == $n) | (.path // .root // .source // empty) ] | first // empty') ||
		die 'cannot read the marketplace list'
}

plugin_listed() {
	host=$1
	capture "$host" plugin list --json
	status=0
	printf '%s\n' "$captured" | jq -e --arg id "$PLUGIN_ID" --arg name "$PLUGIN_NAME" --arg market "$MARKETPLACE" \
		'[ .. | objects | select(
			.id? == $id or .plugin? == $id or
			(.name? == $name and ((.marketplace // .marketplaceName // $market) == $market))
		) ] | length > 0' >/dev/null || status=$?
	[ "$status" -eq 0 ] && return 0
	[ "$status" -eq 1 ] && return 1
	die "cannot read the $host plugin list"
}

grok_count() {
	capture grok plugin list --json
	grok_entries=$(printf '%s\n' "$captured" | jq -r --arg n "$PLUGIN_NAME" \
		'(if type == "array" then . else (.plugins // .installed // []) end) | map(select(.name == $n)) | length') ||
		die 'cannot read the Grok plugin list'
}

uninstall_grok_entries() {
	grok_count
	count=$grok_entries
	guard=$count
	while [ "$count" -gt 0 ]; do
		must grok plugin uninstall --confirm "$PLUGIN_NAME"
		grok_count
		count=$grok_entries
		guard=$((guard - 1))
		[ "$guard" -ge 0 ] || die 'grok still lists agent-practice-diagramming after uninstall'
	done
}

hash_tree() {
	tree=$1
	files=$work/files
	sums=$work/sums
	(
		cd "$tree" || exit 1
		find . -type f ! -name .build-marker -print >"$work/unsorted" || exit 1
		LC_ALL=C sort -o "$files" "$work/unsorted"
	) || die 'cannot list the plugin tree'
	: >"$sums"
	while IFS= read -r file; do
		if command -v sha256sum >/dev/null 2>&1; then
			sha256sum "$tree/$file" >>"$sums" || die "cannot hash $file"
		else
			shasum -a 256 "$tree/$file" >>"$sums" || die "cannot hash $file"
		fi
	done <"$files"
	[ -s "$sums" ] || die 'the plugin tree has no files'
	if command -v sha256sum >/dev/null 2>&1; then
		sum=$(sha256sum "$sums") || die 'cannot hash the plugin tree'
	else
		sum=$(shasum -a 256 "$sums") || die 'cannot hash the plugin tree'
	fi
	tree_hash=${sum%% *}
}

stage_plugin() {
	[ ! -L "$stage" ] || die "$stage is a symlink; refusing to replace it"
	mkdir -p "$stage/versions"
	work=$(mktemp -d "$stage/.staging.XXXXXXXX")
	mkdir "$work/tree"
	cp -a "$checkout/.claude-plugin" "$checkout/.agents" "$checkout/plugin" "$work/tree/"
	hash_tree "$work/tree"
	hash=$tree_hash
	version=$stage/versions/$hash
	printf 'hash=%s\nsource=%s\n' "$hash" "$checkout" >"$work/tree/.build-marker"
	publishing=$stage/versions/.$hash.publishing
	rm -rf "$publishing"
	mv "$work/tree" "$publishing"
	if [ -d "$version" ]; then
		rm -rf "$publishing"
	else
		mv "$publishing" "$version" || die "cannot publish $version"
	fi
	ln -s "versions/$hash" "$work/current-link"
	if [ -e "$stage_current" ] && [ ! -L "$stage_current" ]; then
		die "$stage_current exists and is not a symlink"
	fi
	mv -f "$work/current-link" "$stage_current"
	cleanup
	work=
}

remove_stage() {
	[ ! -L "$stage" ] || die "$stage is a symlink; refusing to remove it"
	if [ -e "$stage" ]; then
		rm -rf "$stage"
	fi
}

print_plan() {
	if [ "$do_uninstall" -eq 1 ]; then
		printf 'dry-run: uninstall host registrations for [%s]\n' "$selected"
		# shellcheck disable=SC2086
		for host in $selected; do
			case $host in
			claude)
				printf 'dry-run: claude plugin uninstall %s --scope user\n' "$PLUGIN_ID"
				printf 'dry-run: claude plugin marketplace remove %s\n' "$MARKETPLACE"
				;;
			codex)
				printf 'dry-run: codex plugin remove %s\n' "$PLUGIN_ID"
				printf 'dry-run: codex plugin marketplace remove %s\n' "$MARKETPLACE"
				;;
			grok) printf 'dry-run: grok plugin uninstall --confirm %s\n' "$PLUGIN_NAME" ;;
			agy) printf 'dry-run: agy plugin uninstall %s\n' "$PLUGIN_NAME" ;;
			esac
		done
		case $host_mode in
		auto | all | none) printf 'dry-run: remove %s\n' "$stage" ;;
		esac
	else
		printf 'dry-run: stage %s to %s\n' "$checkout" "$stage_current"
		# shellcheck disable=SC2086
		for host in $selected; do
			case $host in
			claude)
				printf 'dry-run: claude plugin marketplace list --json\n'
				printf 'dry-run: claude plugin marketplace update %s, or remove it and claude plugin marketplace add --scope user %s\n' \
					"$MARKETPLACE" "$stage_current"
				printf 'dry-run: claude plugin install %s --scope user\n' "$PLUGIN_ID"
				printf 'dry-run: claude plugin list --json\n'
				;;
			codex)
				printf 'dry-run: codex plugin marketplace list --json\n'
				printf 'dry-run: codex plugin marketplace add %s when the root differs\n' "$stage_current"
				printf 'dry-run: codex plugin add %s\n' "$PLUGIN_ID"
				printf 'dry-run: codex plugin list --json\n'
				;;
			grok)
				printf 'dry-run: grok plugin list --json\n'
				printf 'dry-run: grok plugin uninstall --confirm %s\n' "$PLUGIN_NAME"
				printf 'dry-run: grok plugin install %s --trust\n' "$plugin_dir"
				;;
			agy)
				printf 'dry-run: agy plugin validate --strict %s\n' "$plugin_dir"
				printf 'dry-run: agy plugin install %s\n' "$plugin_dir"
				;;
			esac
		done
	fi
	if [ "$check_renderer" -eq 1 ]; then
		printf 'dry-run: %s --check-bundled\n' "$setup"
	fi
	if [ "$install_plantuml" -eq 1 ]; then
		printf 'dry-run: %s\n' "$setup"
	fi
}

register_claude() {
	capture claude plugin marketplace list --json
	read_market_path
	if [ "$market_path" = "$stage_current" ]; then
		must claude plugin marketplace update "$MARKETPLACE"
	else
		if [ -n "$market_path" ]; then
			must claude plugin marketplace remove "$MARKETPLACE"
		fi
		must claude plugin marketplace add --scope user "$stage_current"
	fi
	if plugin_listed claude; then
		claude plugin update "$PLUGIN_ID" || must claude plugin install "$PLUGIN_ID" --scope user
	else
		must claude plugin install "$PLUGIN_ID" --scope user
	fi
	plugin_listed claude || die 'claude plugin list does not show agent-practice-diagramming'
	printf 'Registered Claude Code from %s\n' "$stage_current"
}

register_codex() {
	capture codex plugin marketplace list --json
	read_market_path
	if [ "$market_path" != "$stage_current" ]; then
		if [ -n "$market_path" ]; then
			must codex plugin marketplace remove "$MARKETPLACE"
		fi
		must codex plugin marketplace add "$stage_current"
	fi
	if ! plugin_listed codex; then
		must codex plugin add "$PLUGIN_ID"
	fi
	plugin_listed codex || die 'codex plugin list does not show agent-practice-diagramming'
	printf 'Registered Codex from %s\n' "$stage_current"
}

register_grok() {
	uninstall_grok_entries
	must grok plugin install "$plugin_dir" --trust
	grok_count
	[ "$grok_entries" -eq 1 ] || die "grok plugin list has $grok_entries agent-practice-diagramming entries"
	printf 'Registered Grok from %s\n' "$plugin_dir"
}

register_agy() {
	must agy plugin install "$plugin_dir"
	printf 'Registered Antigravity from %s\n' "$plugin_dir"
}

uninstall_claude() {
	if plugin_listed claude; then
		must claude plugin uninstall "$PLUGIN_ID" --scope user
	fi
	capture claude plugin marketplace list --json
	read_market_path
	if [ -n "$market_path" ]; then
		must claude plugin marketplace remove "$MARKETPLACE"
	fi
	printf 'Removed the Claude Code registration\n'
}

uninstall_codex() {
	if plugin_listed codex; then
		must codex plugin remove "$PLUGIN_ID"
	fi
	capture codex plugin marketplace list --json
	read_market_path
	if [ -n "$market_path" ]; then
		must codex plugin marketplace remove "$MARKETPLACE"
	fi
	printf 'Removed the Codex registration\n'
}

uninstall_grok() {
	uninstall_grok_entries
	printf 'Removed the Grok registration\n'
}

uninstall_agy() {
	must agy plugin uninstall "$PLUGIN_NAME"
	printf 'Removed the Antigravity registration\n'
}

if [ "$dry_run" -eq 1 ]; then
	print_plan
	exit 0
fi

if [ "$check_renderer" -eq 1 ]; then
	must "$setup" --check-bundled
fi

if [ -n "$selected" ]; then
	command -v jq >/dev/null 2>&1 || die 'jq is required to register agent plugins'
fi

if [ "$do_uninstall" -eq 1 ]; then
	# shellcheck disable=SC2086
	for host in $selected; do
		case $host in
		claude) uninstall_claude ;;
		codex) uninstall_codex ;;
		grok) uninstall_grok ;;
		agy) uninstall_agy ;;
		esac
	done
	case $host_mode in
	auto | all | none) remove_stage ;;
	esac
	exit 0
fi

stage_plugin
case " $selected " in
*" agy "*) must agy plugin validate --strict "$plugin_dir" ;;
esac
# shellcheck disable=SC2086
for host in $selected; do
	case $host in
	claude) register_claude ;;
	codex) register_codex ;;
	grok) register_grok ;;
	agy) register_agy ;;
	esac
done

if [ -z "$selected" ]; then
	printf 'Staged the plugin at %s\n' "$stage_current"
fi

if [ "$install_plantuml" -eq 1 ]; then
	must "$setup"
fi
