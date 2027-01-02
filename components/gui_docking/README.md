# gui_docking

Pure-Redblue docking layout component for `tui`, `rbos-fb` (framebuffer command
stream), and `wasm` command-stream targets.

## Features

- Binary split-pane layout trees with horizontal/vertical orientation, ratio,
  configurable divider width, immutable updates, and unique node identifiers.
- Minimum-size constraints per pane composed through nested splits, with
  proportional fallback for infeasible rectangles.
- Deterministic layout computation (sanitized rects, bounded coordinates,
  preorder pane/splitter indexes) and hit testing for panes and splitters.
- Splitter drag/resize with min-size clamping and layout round-tripping.
- Deterministic, compact, versioned JSON layout serialization with escaping,
  UTF-8-safe text, depth/node budgets, and safe parse fallbacks.
- Grapheme-safe TUI border/title rendering with configurable borders/titles.
- rbos framebuffer and WASM frame builders emitting equivalent command streams
  (`fill_rect`, `draw_text`) with sanitized colors and options.

## Usage

```redblue
import gui_docking as gd

let root = gd.split_horizontal(
  "main",
  0.5,
  gd.pane_with("left", "Files", {min_width: 8, min_height: 3}),
  gd.pane("right", "Editor")
)

let layout = gd.compute_layout(root, {x: 0, y: 0, width: 80, height: 24})
let tui = gd.render_tui(root, {width: 80, height: 24})
let fb = gd.render_rbos_fb(root, {width: 320, height: 200}, {})
let wasm = gd.render_wasm(root, {width: 320, height: 200}, {})
let saved = gd.serialize_layout(root)
let restored = gd.deserialize_layout(saved)
```

## Safety and immutability

- All exported helpers validate inputs and fail closed to bounded defaults:
  layout trees are limited to `max_depth_limit()` and `max_nodes_limit()`,
  text is sanitized (ANSI/OSC/control/CRLF/bidi/zero-width stripping) and capped,
  colors must be `#rgb`/`#rrggbb` hex strings (or `transparent`/`none` for
  empty), clamp fallbacks are constrained to validated bounds, JSON input is
  length- and nesting-checked before parsing, and hit-testing rejects
  malformed, fractional, or out-of-range layout records.
- Layout and node values use copy-on-write persistence. Updates clone the
  modified path and never mutate the input tree or previously returned trees;
  untouched subtrees may be shared by reference and must be treated as
  immutable by callers (field mutation of shared raw nodes is not supported).
- TUI frames are bounded to 160x80 cells; rbos/WASM framebuffer targets are
  bounded to 4096 per dimension and 1,000,000 pixels.

## Tests

Run from the component directory:

```sh
rb test
```

Or via the delta gate:

```sh
ops-core/verify.sh gui_docking
```
