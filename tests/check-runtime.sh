#!/bin/sh
set -eu

work=$(mktemp -d "${TMPDIR:-/tmp}/plantuml-runtime.XXXXXXXX")
trap 'rm -rf "$work"' 0
mkdir "$work/tools" "$work/with-mise"
test_shell=$(command -v "${TEST_SHELL:-sh}")
PLANTUML_TEST_JAVA=$(command -v java)
export PLANTUML_TEST_JAVA
export PLANTUML_TEST_TOOLS="$work/tools" PLANTUML_TEST_LOG="$work/mise.log"
for tool in dirname dot rm; do
	executable=$(command -v "$tool")
	if [ "$executable" = "$tool" ]; then
		executable=$(which "$tool")
	fi
	ln -s "$executable" "$work/tools/$tool"
done
cat >"$work/tools/java" <<'JAVA'
#!/bin/sh
set -eu
[ "$GRAPHVIZ_DOT" = "$PLANTUML_TEST_TOOLS/dot" ]
exec "$PLANTUML_TEST_JAVA" "$@"
JAVA
cat >"$work/with-mise/mise" <<'MISE'
#!/bin/sh
set -eu
[ "$1" = -C ]
[ -f "$2/mise.toml" ]
case "$3:$4:$5:$6" in
which:--tool:conda:openjdk:java | which:--tool:conda:graphviz:dot) ;;
*) exit 1 ;;
esac
printf '%s\n' "$5" >>"$PLANTUML_TEST_LOG"
printf '%s/%s\n' "$PLANTUML_TEST_TOOLS" "$6"
MISE
chmod +x "$work/tools/java" "$work/with-mise/mise"
cat >"$work/input.puml" <<'PUML'
@startuml
!include <C4/C4_Context>
Person(reader, "Reader")
System(plugin, "Diagram plugin")
Rel(reader, plugin, "Renders")
@enduml
PUML
export PATH="$work/with-mise:$work/tools"
unset AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS
launcher=plugin/skills/explain-with-plantuml/scripts/plantuml

"$test_shell" "$launcher" -failfast2 -tsvg "$work/input.puml"
[ -s "$work/input.svg" ]
[ -s "$PLANTUML_TEST_LOG" ]

export AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS=1
PLANTUML_TEST_LOG=$work/opt-out-mise.log
"$test_shell" "$launcher" -failfast2 -tsvg -o "$work/opt-out" "$work/input.puml"
[ -s "$work/opt-out/input.svg" ]
[ ! -e "$PLANTUML_TEST_LOG" ]

unset AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS
export PATH="$work/tools"
"$test_shell" "$launcher" -failfast2 -tsvg -o "$work/no-mise" "$work/input.puml"
[ -s "$work/no-mise/input.svg" ]
