# Sourced by install.sh. The caller defines the shell options and shared variables.
# shellcheck disable=SC2154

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
				printf 'dry-run: agy plugin validate --strict on the candidate plugin before publication\n'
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
