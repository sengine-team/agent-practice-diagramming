#!/bin/sh
set -eu
work=$(mktemp -d "${TMPDIR:-/tmp}/diagram-render.XXXXXXXX")
trap 'rm -rf "$work"' 0
case $1 in
guides)
	for doc in examples/opinionated-builds/install.md examples/opinionated-builds/manual.md README.md; do
		sed -n 's/^!\[.\{30,\}\](\([^)]*\.svg\))$/\1/p' "$doc" >"$work/links"
		case $doc in
		README.md) expected=3 ;;
		*) expected=1 ;;
		esac
		[ "$(wc -l <"$work/links")" -eq "$expected" ]
		while IFS= read -r link; do
			source=${link%.svg}.puml
			grep -Fq "[Diagram source]($source)" "$doc"
			cp "$(dirname "$doc")/$source" "$work/input.puml"
			plantuml -failfast2 -tsvg "$work/input.puml"
			for svg in "$work/input.svg" "$(dirname "$doc")/$link"; do
				xmllint --xpath '//*[local-name()="text"]/text()' "$svg" >"$work/${svg##*/}.labels"
				rsvg-convert -o "$work/preview.png" "$svg"
			done
			diff "$work/input.svg.labels" "$work/${link##*/}.labels"
		done <"$work/links"
	done
	;;
notation)
	awk -v dir="$work" '
		/^```plantuml$/ {file=dir "/" ++n ".puml"; next}
		/^```$/ {if(file) close(file); file=""; next}
		file {print > file}
		END {if(n!=4) exit 1}
	' plugin/skills/illustrate-doc/references/diagram-guide.md
	plantuml -failfast2 -tsvg "$work"/*.puml
	for n in 1 2 3 4; do rsvg-convert -o "$work/$n.png" "$work/$n.svg"; done
	;;
*) exit 2 ;;
esac
