#!/bin/sh
set -eu

root=$(CDPATH='' cd -P "$(dirname "$0")/.." && pwd -P)
checker=$root/plugin/skills/explain-with-plantuml/scripts/diagram-check
work=$(mktemp -d "${TMPDIR:-/tmp}/diagram-check-test.XXXXXXXX")
trap 'rm -rf "$work"' 0

make_valid_puml() {
	printf "@startuml\n' Source: spec fixture for diagram-check.\nA -> B : Hello\n@enduml\n" >"$1"
}

make_stub_plantuml() {
	cat >"$1" <<'EOF'
#!/bin/sh
set -eu
echo "called:$*" >>"$(dirname "$0")/stub.log"
exit 99
EOF
	chmod +x "$1"
}

expect_fail_with() {
	needle=$1
	shift
	rc=0
	"$@" >"$work/out" 2>"$work/err" || rc=$?
	if [ "$rc" -eq 0 ]; then
		echo "expected failure containing '$needle', got exit 0" >&2
		cat "$work/out" "$work/err" >&2
		exit 1
	fi
	if ! grep -Fq "$needle" "$work/err"; then
		echo "expected stderr to include '$needle', got:" >&2
		cat "$work/err" >&2
		exit 1
	fi
}

case ${1-} in
remote-include)
	make_stub_plantuml "$work/stub-plantuml"
	printf "@startuml\n' Source: remote test.\n!include https://example.com/C4.puml\nA -> B\n@enduml\n" >"$work/https.puml"
	expect_fail_with 'forbidden remote include' "$checker" --plantuml "$work/stub-plantuml" "$work/https.puml"
	printf "@startuml\n' Source: remote url directive.\n!includeurl http://example.com/C4.puml\nA -> B\n@enduml\n" >"$work/url.puml"
	expect_fail_with 'forbidden remote include' "$checker" --plantuml "$work/stub-plantuml" "$work/url.puml"
	[ ! -e "$work/stub.log" ] || {
		echo 'renderer was invoked despite forbidden remote include' >&2
		exit 1
	}
	;;
local-and-stdlib-include)
	printf "@startuml\n' Source: missing local include.\n!include missing-part.iuml\nA -> B\n@enduml\n" >"$work/missing.puml"
	expect_fail_with 'missing local include' "$checker" "$work/missing.puml"
	printf "@startuml\n' Source: unknown stdlib.\n!include <no_such_lib/Foo>\nA -> B\n@enduml\n" >"$work/badstd.puml"
	expect_fail_with 'unknown stdlib library' "$checker" "$work/badstd.puml"
	printf 'System(s, "App")\n' >"$work/part.iuml"
	printf "@startuml\n' Source: valid local and stdlib.\n!include <C4/C4_Context>\n!include part.iuml\nPerson(u, \"User\")\nRel(u, s, \"Uses\")\n@enduml\n" >"$work/ok.puml"
	"$checker" "$work/ok.puml" >/dev/null
	;;
source-comments)
	printf '@startuml\nA -> B : No comment\n@enduml\n' >"$work/nocomment.puml"
	expect_fail_with 'missing source comments' "$checker" --no-render "$work/nocomment.puml"
	"$checker" --no-render --allow-no-comments "$work/nocomment.puml" >/dev/null
	;;
render-error-line)
	printf '<svg viewBox="0 0 100 100"><text>keep</text></svg>\n' >"$work/bad.svg"
	printf "@startuml\n' Source: syntax error on line 4.\nA -> B\n!!!invalid syntax\n@enduml\n" >"$work/bad.puml"
	expect_fail_with 'Error line 4' "$checker" "$work/bad.puml"
	grep -Fq '>keep<' "$work/bad.svg"
	;;
svg-macros-and-aspect)
	printf "@startuml\n' Source: unexpanded procedure call.\nA -> B : \$detail()\n@enduml\n" >"$work/macro.puml"
	expect_fail_with 'unexpanded macro' "$checker" "$work/macro.puml"
	printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 100"><text>wide</text></svg>\n' >"$work/wide.svg"
	expect_fail_with 'extreme aspect ratio' "$checker" "$work/wide.svg"
	printf '<svg><unclosed></svg>\n' >"$work/broken.svg"
	expect_fail_with 'invalid SVG XML' "$checker" "$work/broken.svg"
	;;
markdown-checks)
	mkdir -p "$work/diagrams"
	make_valid_puml "$work/diagrams/flow.puml"
	"$checker" --write "$work/diagrams/flow.puml" >/dev/null
	printf '![](diagrams/flow.svg)\n\n[Diagram source](diagrams/flow.puml)\n' >"$work/no-alt.md"
	expect_fail_with 'missing alt-text' "$checker" "$work/no-alt.md"
	printf '![diagram](diagrams/flow.svg)\n\n[Diagram source](diagrams/flow.puml)\n' >"$work/generic-alt.md"
	expect_fail_with 'generic alt-text' "$checker" "$work/generic-alt.md"
	printf '![A sends a greeting message to B in the flow.](/abs/flow.svg)\n' >"$work/abs.md"
	expect_fail_with 'must be relative' "$checker" "$work/abs.md"
	printf '![A sends a greeting message to B in the flow.](diagrams/flow.svg)\n' >"$work/no-src-link.md"
	expect_fail_with 'missing relative link to companion source' "$checker" "$work/no-src-link.md"
	printf '![A sends a greeting message to B in the flow.](diagrams/flow.svg)\n\n[Diagram source](diagrams/missing.puml)\n' >"$work/bad-src.md"
	expect_fail_with 'missing diagram source' "$checker" "$work/bad-src.md"
	;;
stale-and-clean)
	mkdir -p "$work/diagrams"
	printf 'skinparam shadowing false\n' >"$work/diagrams/shared.puml"
	make_valid_puml "$work/diagrams/flow.puml"
	expect_fail_with 'stale: missing SVG' "$checker" --check-stale "$work/diagrams/flow.puml"
	"$checker" --write "$work/diagrams/flow.puml" >/dev/null
	printf '# Flow\n\n![A sends a greeting message directly to B in the sequence.](diagrams/flow.svg)\n\n[Diagram source](diagrams/flow.puml)\n' >"$work/guide.md"
	"$checker" --check-stale "$work/diagrams" "$work/guide.md" >/dev/null
	printf "@startuml\n' Source: spec fixture updated.\nA -> B : Updated label\n@enduml\n" >"$work/diagrams/flow.puml"
	expect_fail_with 'stale:' "$checker" --check-stale "$work/diagrams/flow.puml"
	;;
repo-clean-pass)
	"$checker" --check-stale "$root/examples/field-notes" "$root/docs/diagrams" "$root/docs/architecture/README.md"
	;;
batch-and-fallback)
	mkdir -p "$work/b"
	make_valid_puml "$work/b/one.puml"
	make_valid_puml "$work/b/two.puml"
	printf '#!/bin/sh\necho call >>"%s/calls"\nexec "%s/plugin/skills/explain-with-plantuml/scripts/plantuml" "$@"\n' "$work" "$root" >"$work/count-puml"
	chmod +x "$work/count-puml"
	"$checker" --plantuml "$work/count-puml" "$work/b" >/dev/null
	[ "$(wc -l <"$work/calls")" -eq 1 ]
	printf "@startuml\n' Source: broken batch member.\nA -> B\n!!!invalid syntax\n@enduml\n" >"$work/b/bad.puml"
	expect_fail_with 'bad.puml: Error line 4' "$checker" "$work/b"
	;;
*) exit 2 ;;
esac
