#!/bin/sh

install_notices() {
	notice_runtime=$1 notice_dir=$2
	[ -s "$notice_runtime/LICENSE-PlantUML" ] || fail 'The bundled PlantUML MIT notice is missing.'
	for source_notice in "$notice_runtime"/LICENSE-* "$notice_runtime"/NOTICE-* "$notice_runtime/SOURCE"; do
		notice=$notice_dir/${source_notice##*/}
		cmp -s "$source_notice" "$notice" && continue
		[ ! -d "$notice" ] || fail "Cannot install $notice because it is a directory."
		notice_tmp=$(mktemp "$notice_dir/.plantuml-license.XXXXXXXX")
		cp "$source_notice" "$notice_tmp"
		chmod 644 "$notice_tmp"
		mv -f "$notice_tmp" "$notice"
	done
}

repair_managed_notice() {
	probe_launcher=$1 managed_launcher=$2 managed_jar=$3
	write_launcher >"$probe_launcher"
	if cmp -s "$probe_launcher" "$managed_launcher"; then
		verify_jar "$managed_jar"
		install_notices "$4" "$5"
	fi
}
