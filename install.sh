#!/bin/sh
set -eu

usage() {
	printf '%s\n' 'Usage: sh install.sh {claude|codex|grok|agy}'
}

if [ "$#" -ne 1 ]; then
	usage >&2
	exit 2
fi

checkout=$(CDPATH='' cd -P "$(dirname "$0")" && pwd -P)
cd "$checkout"

case $1 in
claude) exec claude plugin install agent-practice-diagramming --marketplace "$checkout" ;;
codex)
	codex plugin marketplace add "$checkout"
	exec codex plugin add agent-practice-diagramming@agent-practice-diagramming-local
	;;
grok) exec grok plugin install "$checkout/plugin" --trust ;;
agy) exec agy plugin install "$checkout/plugin" ;;
--help | -h) usage ;;
*)
	usage >&2
	exit 2
	;;
esac
