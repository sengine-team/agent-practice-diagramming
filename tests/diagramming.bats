setup() {
	cd "$BATS_TEST_DIRNAME/.." || return 1
	pilot=examples/opinionated-builds
}

@test "pilots render as SVGs with the shipped labels and accessible embeds" {
	for doc in install manual; do
		link=$(sed -n 's/^!\[.\{30,\}\](\(diagrams\/[^)]*\.svg\))$/\1/p' "$pilot/$doc.md")
		[[ -n $link ]]
		source=${link%.svg}.puml
		grep -Fq "[Diagram source]($source)" "$pilot/$doc.md"
		cp "$pilot/$source" "$BATS_TEST_TMPDIR/input.puml"
		plantuml -failfast2 -tsvg "$BATS_TEST_TMPDIR/input.puml"
		for svg in "$BATS_TEST_TMPDIR/input.svg" "$pilot/$link"; do
			[[ $(xmllint --xpath 'local-name(/*)' "$svg") == svg ]]
			xmllint --xpath '//*[local-name()="text"]/text()' "$svg" >"$BATS_TEST_TMPDIR/labels"
			[[ -s $BATS_TEST_TMPDIR/labels ]]
			rsvg-convert -o "$BATS_TEST_TMPDIR/preview.png" "$svg"
		done
		diff "$BATS_TEST_TMPDIR/labels" <(xmllint --xpath '//*[local-name()="text"]/text()' "$BATS_TEST_TMPDIR/input.svg")
	done
}

@test "four examples from the installed skill reference render" {
	awk -v dir="$BATS_TEST_TMPDIR" '
		/^\x60\x60\x60plantuml$/ {file=dir "/" ++n ".puml"; next}
		/^\x60\x60\x60$/ {if(file) close(file); file=""; next}
		file {print > file}
		END {if(n!=4) exit 1}
	' plugin/skills/illustrate-doc/references/diagram-guide.md
	plantuml -failfast2 -tsvg "$BATS_TEST_TMPDIR"/*.puml
	for n in 1 2 3 4; do
		rsvg-convert -o "$BATS_TEST_TMPDIR/$n.png" "$BATS_TEST_TMPDIR/$n.svg"
	done
}

@test "marketplaces resolve to the payload carrying both skills" {
	for catalog in .claude-plugin/marketplace.json .agents/plugins/marketplace.json; do
		path=$(jq -er '.plugins[] | select(.name=="diagramming") | .source | if type=="object" then .path else . end' "$catalog")
		for host in claude codex antigravity; do
			jq -e '.name=="diagramming" and (.version|length>0)' "$path/.$host-plugin/plugin.json"
		done
		for skill in illustrate-doc scan-diagrams; do
			grep -Fxq "name: $skill" "$path/skills/$skill/SKILL.md"
		done
	done
}

@test "scratch cleanup preserves locked runs and unrelated files" {
	export BUILD_SCRATCH_ROOT="$BATS_TEST_TMPDIR/scratch root"
	mkdir "$BUILD_SCRATCH_ROOT"
	mkdir "$BUILD_SCRATCH_ROOT/diagramming.keep"
	scripts/with-build-scratch printenv TMPDIR >"$BATS_TEST_TMPDIR/finished"
	scripts/with-build-scratch bash -se <<'OUTER'
export outer_run=$TMPDIR
scripts/with-build-scratch bash -se <<'INNER'
[[ $TMPDIR != "$outer_run" && $TMPDIR == "$BUILD_SCRATCH_ROOT"/diagramming.* ]]
just clean
[[ -f $outer_run/.nobackup && -f $TMPDIR/.nobackup ]]
[[ ! -e $(cat "$BATS_TEST_TMPDIR/finished") ]]
INNER
OUTER
	just clean
	just clean
	runs=("$BUILD_SCRATCH_ROOT"/diagramming.*)
	[[ ${runs[*]} == "$BUILD_SCRATCH_ROOT/diagramming.keep" ]]
}
