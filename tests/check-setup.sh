#!/bin/sh
set -eu

work=$(mktemp -d "${TMPDIR:-/tmp}/plantuml-install.XXXXXXXX")
trap 'rm -rf "$work"' 0
mkdir "$work/tools"
for tool in cat chmod cmp cp dirname dot grep java ln mkdir mktemp mv rm; do
	executable=$(command -v "$tool")
	if [ "$executable" = "$tool" ]; then
		# BusyBox can select an applet before resolving an executable on PATH.
		executable=$(which "$tool")
	fi
	ln -s "$executable" "$work/tools/$tool"
done
if command -v sha256sum >/dev/null; then
	ln -s "$(command -v sha256sum)" "$work/tools/sha256sum"
else
	ln -s "$(command -v shasum)" "$work/tools/shasum"
fi
test_shell=$(command -v "${TEST_SHELL:-sh}")
skill=plugin/skills/explain-with-plantuml
export PLANTUML_PREFIX="$work/install prefix"
export PATH="$work/tools"
install_dir=$PLANTUML_PREFIX/share/agent-practice-diagramming
notice=$install_dir/LICENSE-PlantUML

# The restricted PATH has Java and dot but no standalone plantuml.
AGENT_PRACTICE_DIAGRAMMING_USE_SYSTEM_TOOLS=1 "$test_shell" "$skill/scripts/setup-plantuml" --check-bundled
[ ! -e "$PLANTUML_PREFIX" ]

"$test_shell" "$skill/scripts/setup-plantuml"
for record in "$skill/runtime"/LICENSE-* "$skill/runtime"/NOTICE-* "$skill/runtime"/SOURCE; do
	cmp "$record" "$install_dir/${record##*/}"
done
cmp "$skill/runtime/plantuml.jar" "$install_dir/plantuml-mit-1.2026.9.jar"
rm "$notice" "$install_dir/SOURCE"
"$test_shell" "$skill/scripts/setup-plantuml"
cmp "$skill/runtime/LICENSE-PlantUML" "$notice"
cmp "$skill/runtime/SOURCE" "$install_dir/SOURCE"

export PATH="$PLANTUML_PREFIX/bin:$PATH"
rm "$notice"
"$test_shell" "$skill/scripts/setup-plantuml" --check
[ ! -e "$notice" ]
"$test_shell" "$skill/scripts/setup-plantuml"
cmp "$skill/runtime/LICENSE-PlantUML" "$notice"
