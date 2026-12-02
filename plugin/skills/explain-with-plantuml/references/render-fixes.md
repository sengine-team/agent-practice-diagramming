# Fix a render the reader cannot read

`skill_dir` below is the absolute path of the explain-with-plantuml skill directory, the one that holds `SKILL.md`.

Open the SVG at the width the reader will see it. A document page is about 600 to 900 pixels wide: `rsvg-convert -w 600 diagram.svg -o preview.png` gives a preview you can open. Then use the first row below that matches what you see. Render and look again after each change.

| What you see | Change |
| --- | --- |
| The picture is too wide and shrinks below a readable size | If `left to right direction` or `LAYOUT_LEFT_RIGHT()` is set, remove it. A picture is usually wide because many boxes share one row: group some of them with `together { ... }`, chain them with hidden links, or split the picture. Shorten labels, and add `skinparam wrapWidth 160` so long labels wrap. |
| A sequence is too wide because of long messages | Add `skinparam maxMessageSize 120`. Move detail from the arrow into a note. |
| A tall chain of boxes would read better across | Add `left to right direction`, or `LAYOUT_LEFT_RIGHT()` in C4. |
| Too many boxes to follow | Split it into two pictures, each answering one question. A container view and a separate check or flow view read better than one combined view. |
| Labels overlap lines | Shorten the label. In component, class, use case and C4 diagrams, add `skinparam nodesep 40` and `skinparam ranksep 50` to space nodes. Activity diagrams ignore those two settings, so keep their guard text to a few words. |
| Two related boxes land far apart | Try one of these, in order. Group them with `together { ... }`. In component and class diagrams, add a hidden link, `a -[hidden]-> b`, which pulls them together without drawing an arrow. In C4, use `Lay_R(a, b)` or `Lay_D(a, b)`, which are already hidden. Hidden links do not work in activity or sequence diagrams. |
| Text is too small at the reading width | Add `skinparam defaultFontSize 15`. If that makes it too wide, split the picture instead. |
| C4 labels show stereotypes the reader does not need | Add `HIDE_STEREOTYPE()`. |

## When the render fails

- `-failfast2` checks syntax before rendering. If any diagram has an error, it writes no image and exits non-zero. It does not say which line failed, so render again without it to see `Error line N`. Fix the first reported line before reading any other message.
- For an `!include <...>` error, list the bundled libraries with `"$skill_dir/scripts/plantuml" -stdlib` and check the name. C4 lives under `<C4/...>`, such as `<C4/C4_Container>`.
- If a Graphviz layout fails, run `"$skill_dir/scripts/plantuml" -testdot`.
- A render can exit 0 and still be wrong. Search the SVG text for your labels, for example with `xmllint --xpath '//*[local-name()="text"]/text()' diagram.svg`. Look for any procedure or macro name printed as literal text, such as `$detail()`: that means a call was not expanded. The [Salt guide](salt-wireframes.md#reuse-sources-across-pane-and-screen-renders) shows one such case and its fix.
