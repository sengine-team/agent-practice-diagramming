# Sourced by install.sh. The caller defines die, must, capture, the shell options, and shared variables.
# shellcheck disable=SC2154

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
