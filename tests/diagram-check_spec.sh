# ShellSpec checks for the unified diagram-check CLI.
Describe 'diagram-check'
It 'blocks remote http/https and !includeurl directives without invoking PlantUML'
When run script tests/check-diagram-check.sh remote-include
The status should be success
End
It 'verifies local and stdlib !include directives'
When run script tests/check-diagram-check.sh local-and-stdlib-include
The status should be success
End
It 'requires source comments unless --allow-no-comments is set'
When run script tests/check-diagram-check.sh source-comments
The status should be success
End
It 'surfaces exact Error line N in a single render pass without clobbering existing SVGs'
When run script tests/check-diagram-check.sh render-error-line
The status should be success
End
It 'rejects unexpanded macros, extreme aspect ratios, and malformed SVG XML'
When run script tests/check-diagram-check.sh svg-macros-and-aspect
The status should be success
End
It 'enforces Markdown alt-text, relative diagram links, and companion source links'
When run script tests/check-diagram-check.sh markdown-checks
The status should be success
End
It 'detects missing and stale SVGs with --check-stale and updates cleanly with --write'
When run script tests/check-diagram-check.sh stale-and-clean
The status should be success
End
It 'passes cleanly on shipped repository diagrams and guides'
When run script tests/check-diagram-check.sh repo-clean-pass
The status should be success
The stdout should include 'diagram-check: OK'
End
It 'batches multi-file renders into one JVM call and falls back on error'
When run script tests/check-diagram-check.sh batch-and-fallback
The status should be success
End
End
