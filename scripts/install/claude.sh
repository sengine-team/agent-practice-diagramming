# Sourced by install.sh. The caller defines die, must, capture, the shell options, and shared variables.
# shellcheck disable=SC2154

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
		claude plugin update "$PLUGIN_ID" --scope user 9<&- || must claude plugin install "$PLUGIN_ID" --scope user
	else
		must claude plugin install "$PLUGIN_ID" --scope user
	fi
	plugin_listed claude || die 'claude plugin list does not show agent-practice-diagramming'
	printf 'Registered Claude Code from %s\n' "$stage_current"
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
