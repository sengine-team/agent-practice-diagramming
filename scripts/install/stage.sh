# Sourced by install.sh. The caller defines die, cleanup, the shell options, and shared variables.
# shellcheck disable=SC2154

hash_tree() {
	tree=$1
	files=$work/files
	sums=$work/sums
	(
		cd "$tree" || exit 1
		find . -type f ! -name .build-marker -print >"$work/unsorted" || exit 1
		LC_ALL=C sort -o "$files" "$work/unsorted"
	) || die 'cannot list the plugin tree'
	: >"$sums"
	while IFS= read -r file; do
		if command -v sha256sum >/dev/null 2>&1; then
			sha256sum "$tree/$file" >>"$sums" || die "cannot hash $file"
		else
			shasum -a 256 "$tree/$file" >>"$sums" || die "cannot hash $file"
		fi
	done <"$files"
	[ -s "$sums" ] || die 'the plugin tree has no files'
	if command -v sha256sum >/dev/null 2>&1; then
		sum=$(sha256sum "$sums") || die 'cannot hash the plugin tree'
	else
		sum=$(shasum -a 256 "$sums") || die 'cannot hash the plugin tree'
	fi
	tree_hash=${sum%% *}
}

stage_plugin() {
	[ ! -L "$stage" ] || die "$stage is a symlink; refusing to replace it"
	mkdir -p "$stage/versions"
	work=$(mktemp -d "$stage/.staging.XXXXXXXX")
	mkdir "$work/tree"
	cp -a "$checkout/.claude-plugin" "$checkout/.agents" "$checkout/plugin" "$work/tree/"
	hash_tree "$work/tree"
	hash=$tree_hash
	version=$stage/versions/$hash
	printf 'hash=%s\nsource=%s\n' "$hash" "$checkout" >"$work/tree/.build-marker"
	publishing=$stage/versions/.$hash.publishing
	rm -rf "$publishing"
	mv "$work/tree" "$publishing"
	if [ -d "$version" ]; then
		rm -rf "$publishing"
	else
		mv "$publishing" "$version" || die "cannot publish $version"
	fi
	ln -s "versions/$hash" "$work/current-link"
	if [ -e "$stage_current" ] && [ ! -L "$stage_current" ]; then
		die "$stage_current exists and is not a symlink"
	fi
	mv -f "$work/current-link" "$stage_current"
	cleanup
	work=
}

remove_stage() {
	[ ! -L "$stage" ] || die "$stage is a symlink; refusing to remove it"
	if [ -e "$stage" ]; then
		rm -rf "$stage"
	fi
}
