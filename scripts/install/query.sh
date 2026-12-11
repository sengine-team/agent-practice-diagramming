# Sourced by install.sh. The caller defines die, the shell options, and shared variables.
# shellcheck disable=SC2154,SC2034

must() {
	"$@" || die "command failed ($?): $*"
}

capture() {
	captured=$("$@") || die "command failed ($?): $*"
}

read_market_path() {
	market_path=$(printf '%s\n' "$captured" | jq -r --arg n "$MARKETPLACE" \
		'[ .. | objects | select(.name? == $n) | (.path // .root // .source // empty) ] | first // empty') ||
		die 'cannot read the marketplace list'
}

plugin_listed() {
	host=$1
	capture "$host" plugin list --json
	status=0
	printf '%s\n' "$captured" | jq -e --arg id "$PLUGIN_ID" --arg name "$PLUGIN_NAME" --arg market "$MARKETPLACE" \
		'[ .. | objects | select(
			.id? == $id or .plugin? == $id or
			(.name? == $name and ((.marketplace // .marketplaceName // $market) == $market))
		) ] | length > 0' >/dev/null || status=$?
	[ "$status" -eq 0 ] && return 0
	[ "$status" -eq 1 ] && return 1
	die "cannot read the $host plugin list"
}
