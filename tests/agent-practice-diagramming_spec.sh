# ShellSpec runs each check in the selected shell.
Describe 'agent-practice-diagramming'
It 'renders guide, architecture and conversation images with the shipped labels'
When run script tests/check-render.sh guides
The status should be success
End
It 'renders relative inputs with a standalone copy of the installed skill'
When run script tests/check-render.sh bundle
The status should be success
End
It 'renders the four PlantUML notation examples'
When run script tests/check-render.sh notation
The status should be success
End
It 'resolves both marketplaces to the three shipped skills'
When run script tests/check-manifests.sh
The status should be success
End
It 'installs each host from a checkout path with spaces and propagates host failures'
When run script tests/check-install.sh
The status should be success
End
It 'verifies the renderer with a C4 diagram'
When run script plugin/skills/explain-with-plantuml/scripts/setup-plantuml --check
The status should be success
The stdout should include 'Verified'
End
It 'installs runtime notices beside the JAR and restores them on rerun'
When run script tests/check-setup.sh
The status should be success
The stdout should include 'Verified'
End
It 'uses mise by default and supports system tools with or without mise'
When run script tests/check-runtime.sh
The status should be success
End
It 'ensures scratch cleanup preserves active runs and unrelated files'
When run script tests/check-scratch.sh
The status should be success
End
End
