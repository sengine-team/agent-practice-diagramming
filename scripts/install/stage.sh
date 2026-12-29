# Sourced by install.sh. The caller defines die, cleanup, the shell options, and shared variables.
# shellcheck disable=SC2154

stage_plugin() {
	[ ! -L "$stage/versions" ] || die "refusing symlink $stage/versions"
	mkdir -p "$stage/versions"
	work=$(mktemp -d "$stage/.staging.XXXXXXXX")
	mkdir "$work/tree"
	cp -a "$checkout/.claude-plugin" "$checkout/.agents" "$checkout/plugin" "$work/tree/"
	case " $selected " in
	*" agy "*) must agy plugin validate --strict "$work/tree/plugin" ;;
	esac
	hash=$(perl "$checkout/scripts/install/tree-hash.pl" "$work/tree") || die "cannot hash staged files"
	version=$stage/versions/$hash
	printf 'hash=%s\nsource=%s\n' "$hash" "$checkout" >"$work/tree/.build-marker"
	[ ! -L "$version" ] || die "refusing symlink $version"
	# An earlier install may have published this hash. Its files are identical, so keep them.
	perl -MErrno=EEXIST,ENOTEMPTY -e 'rename $ARGV[0], $ARGV[1] or $! == EEXIST or $! == ENOTEMPTY or die "rename: $!"' \
		"$work/tree" "$version" || die "cannot publish $version"
	ln -s "versions/$hash" "$work/current-link"
	if [ -e "$stage_current" ] && [ ! -L "$stage_current" ]; then
		die "$stage_current exists and is not a symlink"
	fi
	perl -e 'rename $ARGV[0], $ARGV[1] or die "rename: $!"' "$work/current-link" "$stage_current" || die "cannot replace $stage_current"
	cleanup
	work=
}

remove_stage() {
	rm -rf "$stage"
}
