# Sourced by install.sh. The caller defines die, the shell options, and shared variables.
# shellcheck disable=SC2154,SC2034

must() {
	"$@" 9<&- || die "command failed ($?): $*"
}

capture() {
	captured=$("$@" 9<&-) || die "command failed ($?): $*"
}

read_market_path() {
	market_path=$(printf '%s\n' "$captured" | jq -er --arg n "$MARKETPLACE" \
		'(if type == "array" then . else .marketplaces end) | map(select(.name == $n) | (.path // .root // .installLocation // .source)) | first // ""') ||
		die 'cannot read the marketplace list'
}

plugin_listed() {
	host=$1
	capture "$host" plugin list --json
	status=0
	printf '%s\n' "$captured" | jq -e --arg host "$host" --arg id "$PLUGIN_ID" --arg name "$PLUGIN_NAME" --arg market "$MARKETPLACE" \
		'(if type == "array" then . else .installed end) | any(.[] | select($host != "claude" or (.scope // "user") == "user");
			.id? == $id or .pluginId? == $id or .plugin? == $id or
			(.name? == $name and ((.marketplace // .marketplaceName) == $market))
		)' >/dev/null || status=$?
	[ "$status" -eq 0 ] && return 0
	[ "$status" -eq 1 ] && return 1
	die "cannot read the $host plugin list"
}
