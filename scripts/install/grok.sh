# Sourced by install.sh. The caller defines die, must, capture, the shell options, and shared variables.
# shellcheck disable=SC2154

grok_count() {
	capture grok plugin list --json
	grok_entries=$(printf '%s\n' "$captured" | jq -er --arg n "$PLUGIN_NAME" \
		'(if type == "array" then . else (.plugins // .installed) end) | map(select(.name == $n)) | length') ||
		die 'cannot read the Grok plugin list'
}

uninstall_grok_entries() {
	grok_count
	while [ "$grok_entries" -gt 0 ]; do
		previous=$grok_entries
		must grok plugin uninstall --confirm "$PLUGIN_NAME"
		grok_count
		[ "$grok_entries" -lt "$previous" ] || die 'Grok uninstall did not reduce the entry count'
	done
}

register_grok() {
	uninstall_grok_entries
	must grok plugin install "$plugin_dir" --trust
	grok_count
	[ "$grok_entries" -eq 1 ] || die "grok plugin list has $grok_entries agent-practice-diagramming entries"
	printf 'Registered Grok from %s\n' "$plugin_dir"
}

uninstall_grok() {
	uninstall_grok_entries
	printf 'Removed the Grok registration\n'
}
