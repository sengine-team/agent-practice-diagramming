# Sourced by install.sh. The caller defines die, must, capture, the shell options, and shared variables.
# shellcheck disable=SC2154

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
