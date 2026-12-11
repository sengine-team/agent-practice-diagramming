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
	list=$1
	while :; do
		add_host "${list%%,*}"
		case $list in
		*,*) list=${list#*,} ;;
		*) break ;;
		esac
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

# shellcheck source=scripts/install/query.sh
. "$checkout/scripts/install/query.sh"
# shellcheck source=scripts/install/stage.sh
. "$checkout/scripts/install/stage.sh"
# shellcheck source=scripts/install/plan.sh
. "$checkout/scripts/install/plan.sh"
# shellcheck source=scripts/install/claude.sh
. "$checkout/scripts/install/claude.sh"
# shellcheck source=scripts/install/codex.sh
. "$checkout/scripts/install/codex.sh"
# shellcheck source=scripts/install/grok.sh
. "$checkout/scripts/install/grok.sh"
# shellcheck source=scripts/install/agy.sh
. "$checkout/scripts/install/agy.sh"

data=${XDG_DATA_HOME:-$HOME/.local/share}
case $data in
/*) ;;
*) die 'the data directory must be absolute' ;;
esac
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

command -v perl >/dev/null 2>&1 || die 'Perl is required to lock the install directory'
if [ "$do_uninstall" -eq 0 ]; then
	perl -MDigest::SHA -MFile::Find -e 1 || die 'Perl with Digest::SHA and File::Find is required to stage the plugin'
fi

# Keep installs and removals ordered even while current changes or the stage is deleted.
[ ! -L "$data/agent-practices" ] || die 'refusing a symlink at the install parent'
mkdir -p "$data/agent-practices"
exec 9<"$data/agent-practices"
perl -MFcntl=:flock -e 'open my $dir, "<&=9" or die "open: $!"; flock($dir, LOCK_EX) or die "lock: $!"' || die 'cannot lock the install directory'
[ ! -L "$stage" ] || die "refusing symlink $stage"
trap cleanup 0
trap 'exit 1' HUP INT TERM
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
