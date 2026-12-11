# Sourced by install.sh. The caller defines must, the shell options, and shared variables.
# shellcheck disable=SC2154

register_agy() {
	must agy plugin install "$plugin_dir"
	printf 'Registered Antigravity from %s\n' "$plugin_dir"
}

uninstall_agy() {
	must agy plugin uninstall "$PLUGIN_NAME"
	printf 'Removed the Antigravity registration\n'
}
