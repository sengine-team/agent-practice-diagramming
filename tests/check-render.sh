#!/bin/sh
set -eu
root=$(CDPATH='' cd -P "$(dirname "$0")/.." && pwd -P)
launcher=$root/plugin/skills/explain-with-plantuml/scripts/plantuml
work=$(mktemp -d "${TMPDIR:-/tmp}/diagram-render.XXXXXXXX")
trap 'rm -rf "$work"' 0
# PlantUML puts a non-breaking space in its own text node between wrapped words.
# Font metrics move those nodes. Compare the words, in order.
svg_labels() {
	xmllint --xpath '//*[local-name()="text"]/text()' "$1" >"$work/raw-labels" || return $?
	LC_ALL=C awk '
		BEGIN { nbsp = sprintf("%c%c", 194, 160) }
		{
			line = $0
			gsub(nbsp, "", line)
			gsub(/^[[:space:]]+|[[:space:]]+$/, "", line)
			if (line != "") words = (words == "" ? line : words " " line)
		}
		END { print words }
	' "$work/raw-labels"
}
case $1 in
bundle)
	cp -R plugin/skills/explain-with-plantuml "$work/installed skill"
	cp examples/field-notes/diagrams/*.puml "$work/installed skill/examples/"*.puml "$work/installed skill/examples/salt-patterns/"*.puml "$work/"
	cd "$work"
	"./installed skill/scripts/plantuml" -version >version.txt
	grep -Fq "PlantUML version 1.2026.9 " version.txt
	"./installed skill/scripts/plantuml" -failfast2 -tsvg ./*.puml
	for source in ./*.puml; do xmllint --noout "${source%.puml}.svg"; done
	;;
guides)
	for doc in README.md docs/usage.md docs/architecture/README.md examples/field-notes/install.md examples/field-notes/manual.md; do
		sed -n 's/^!\[.\{30,\}\](\([^)]*\.svg\))$/\1/p' "$doc" >"$work/links"
		case $doc in
		docs/usage.md) expected=3 ;;
		docs/architecture/README.md) expected=6 ;;
		*) expected=1 ;;
		esac
		[ "$(wc -l <"$work/links")" -eq "$expected" ]
		while IFS= read -r link; do
			source=${link%.svg}.puml
			grep -Fq "[Diagram source]($source)" "$doc"
			cp "$(dirname "$doc")/$source" "$work/input.puml"
			"$launcher" -failfast2 -tsvg "$work/input.puml"
			for svg in "$work/input.svg" "$(dirname "$doc")/$link"; do
				svg_labels "$svg" >"$work/${svg##*/}.labels"
				rsvg-convert -o "$work/preview.png" "$svg"
			done
			diff "$work/input.svg.labels" "$work/${link##*/}.labels"
		done <"$work/links"
	done
	;;
notation)
	for guide in illustrate-doc/references/diagram-guide.md:4 explain-with-plantuml/references/notation.md:4; do
		rm -f "$work"/*.puml "$work"/*.svg
		awk -v dir="$work" -v want="${guide##*:}" '
			/^```plantuml$/ {file=dir "/" ++n ".puml"; next}
			/^```$/ {if(file) close(file); file=""; next}
			file {print > file}
			END {if(n!=want) exit 1}
		' "plugin/skills/${guide%:*}"
		"$launcher" -failfast2 -tsvg "$work"/*.puml
		for svg in "$work"/*.svg; do rsvg-convert -o "${svg%.svg}.png" "$svg"; done
	done
	;;
*) exit 2 ;;
esac
