#!/bin/sh
set -eu
for catalog in .claude-plugin/marketplace.json .agents/plugins/marketplace.json; do
	path=$(jq -er 'select(.name=="agentic-diagramming-local") | .plugins[] | select(.name=="agentic-diagramming") | .source | if type=="object" then .path else . end' "$catalog")
	for host in claude codex antigravity; do
		jq -e '.name=="agentic-diagramming" and (.version|length>0)' "$path/.$host-plugin/plugin.json" >/dev/null
	done
	for skill in explain-with-plantuml illustrate-doc scan-diagrams; do
		grep -Fxq "name: $skill" "$path/skills/$skill/SKILL.md"
	done
done
