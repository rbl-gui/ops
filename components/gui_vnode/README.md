# gui_vnode

Pure-Redblue virtual widget tree, keyed diffing, minimal patch generation, safe
layout, and command streams for the `tui`, `rbos-fb`, and `wasm` targets.

## Features

- **Normalized virtual nodes**: text and element nodes with stable keys,
  property bags, styles, children, and optional rects. Invalid inputs (`nothing`,
  non-records, wrong-typed fields, duplicate sibling keys, non-finite numbers,
  unsafe numeric keys, control/format characters) are sanitized deterministically.
  Props, styles, and child lists are rebuilt from whitelisted scalar fields so
  caller records never alias normalized/applied trees or outbound command payloads.
- **Hard bounds and hidden subtrees**: depth, node, child, patch, key, text,
  color, and coordinate limits bound every public entry point. Hidden nodes
  (`style.visible: no` or `props.hidden: yes`) collapse their entire subtree to
  zero rects and empty text before layout or command emission.
- **Keyed diffing with minimal moves**: matched keyed/unkeyed children are
  reconciled using a longest-increasing-subsequence skeleton. Changed children
  emit `update` or `replace` patches, removals emit `remove`, new children emit
  `insert`, and out-of-order survivors emit the minimum number of `move` patches.
- **Patch application**: `apply_patch` / `apply_patches` reconstruct the new
  tree without mutating the old tree (Redblue values are copy-on-write).
- **Safe layout**: `layout(tree, width, height)` clamps zero/negative/fractional
  viewport dimensions, padding, gaps, and child rects. Every rect stays inside
  its parent and viewport.
- **Target command streams**:
  - `commands_for("tui", tree, width, height)` and `render_tui(...)` produce
    terminal clear/draw-text commands and a text frame using grapheme-aware,
    terminal-cell-width clipping (wide glyphs take 2 cells, combining marks 0,
    controls are neutralized).
  - `commands_for("rbos-fb", tree, width, height)` produces framebuffer
    clear/fill-rect/draw-text commands with clamped pixel rectangles.
  - `commands_for("wasm", tree, width, height)` and `wasm_stream(patches)`
    produce deterministic widget/patch command records ready for JSON encoding.
- **Validation and diagnostics**: `tree_errors(tree)` and `is_valid_tree(tree)`.
  Visibility-governing `props`/`style` patches are emitted before `text`/`rect`
  updates so unhiding a collapsed subtree restores its content; exported
  helpers sanitize caller-supplied error, command, patch, and row accumulators.

## Usage

```redblue
import gui_vnode

set old_tree to gui_vnode.box("root", {direction: "column"}, [
    gui_vnode.text_keyed("a", "alpha", {}),
    gui_vnode.text_keyed("b", "beta", {})
])

set patches to gui_vnode.diff(old_tree, new_tree)
set next_tree to gui_vnode.apply_patches(old_tree, patches)
set frame to gui_vnode.render_tui(next_tree, 40, 12)
```

## Tests

From `components/gui_vnode/`:

```sh
rb test src/gui_vnode.rbl
rb test tests/gui_vnode_test.rbl
```

Or from the orchestrator repository root:

```sh
ops-core/verify.sh gui_vnode
```

## License

MIT
