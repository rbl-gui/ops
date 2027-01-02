# gui_flex_layout

Pure-Redblue Flexbox layout engine for `rbl-gui` with immutable layout computation and TUI, `rbos` framebuffer, and WASM command-stream adapters.

## Features
- **Direction**: `row`, `row-reverse`, `column`, `column-reverse` with aliases such as `horizontal`/`vertical`.
- **Wrapping**: `nowrap`, `wrap`, `wrap-reverse`, per-line main-axis packing, and `row_gap`/`column_gap` support.
- **Main-axis distribution**: `start`, `end`, `center`, `space-between`, `space-around`, `space-evenly`.
- **Cross-axis alignment**: `start`, `end`, `center`, `stretch` (including auto cross-size detection) plus per-item `align_self` override. Baseline aliases (`baseline` / `first-baseline` / `last-baseline`) are accepted for compatibility and deterministically normalize to `start`; true baseline metrics are tracked as `[BLOCKED_BY_CORE]` (`gui-018-baseline-metrics`) in `docs/ledger/gui_flex_layout.md`.
- **Flex sizing**: `grow`, `shrink`, `basis`, `min_width`, `min_height`, `max_width`, `max_height` with clamped iterative redistribution.
- **Geometry**: container padding (scalar, list, or per-side record), per-item margins, reversed-axis mapping, and explicit integer snapping for render targets.
- **Hardening**: finite-number checks with validated, ordered, globally bounded clamp ranges, reconciled min/max constraints, coordinate/extent/item-count bounds, zero/negative container and item sizes, malformed option/item skipping, per-codepoint control/bidi/invisible-format stripping (including multi-codepoint grapheme clusters such as CRLF or control + combining mark) and ID/text length caps, bounded scalar-list text coercion with record coercion quarantined pending an atomic record-field-count primitive (`[BLOCKED_BY_CORE]`, see `docs/ledger/gui_flex_layout.md`), bounded normalization/enum parsing, deterministic unique IDs via exact-boundary seen-ID membership tracking (including direct `unique_render_id` calls), copy-returning lookup/hit queries, strict color validation, snapped/rounded renderer output bounds, and display-column-aware UTF-8/CJK/emoji/ZWJ/combining-mark text handling (format-only clusters have zero width).
- **Targets**:
  - TUI: `tui_lines(result, width)` / `render_tui(result, width)` summary lines fitted to terminal width.
  - `rbos` framebuffer: `render_rbos_fb(result, options)` command stream (`fill_rect`, `push_clip`, `draw_text`, `pop_clip`).
  - WASM: `wasm_commands(result)` and `render_wasm(result, options)` layout/place command streams.

## Usage
```redblue
import gui_flex_layout as fl

let items = [
  fl.make_item("nav", {width: 80, height: 24}),
  fl.make_item("main", {width: 120, height: 24}, {grow: 2}),
  fl.make_item("aside", {width: 80, height: 24}, {grow: 1})
]

let result = fl.layout(items, {
  x: 0, y: 0, width: 400, height: 120,
  direction: "row", wrap: "nowrap",
  justify: "start", align_items: "center",
  gap: 8, padding: 4
})

# find_item(result, "main") returns its computed rectangle:
# {x, y, width, height, line, index, ...}

let tui = fl.render_tui(result, 80)
let fb = fl.render_rbos_fb(result, {width: 400, height: 120})
let wasm = fl.render_wasm(result, {})
```

## Semantics
- Containers default to `320x200`, `direction: "row"`, `wrap: "nowrap"`, `justify: "start"`, `align_items: "stretch"`, and `align_content: "stretch"`.
- Item `width`/`height` are explicit base sizes when present. Omitted dimensions are marked auto and can be stretched along the cross axis by `align_items: "stretch"` or `stretch: yes`.
- `grow` distributes positive free space by grow weight; `shrink` distributes negative free space weighted by `shrink * base`. Min/max constraints are respected through bounded redistribution passes.
- Overflow is anchored at the main-start edge for all justify modes; items are never silently dropped.
- `result.items` is emitted in logical flex order (main-start to main-end); each item carries its original `index`.
- All layout, render, and normalization routines are pure and never mutate input items, options, or lists. Input lists are capped at 4096 items at every render/query boundary. `layout` and `sanitize_items` assign deterministic `item-N` IDs to empty IDs and deterministic `#N` suffixes to duplicates so lookups, hits, and labels stay unambiguous. Renderers also suffix duplicate forged IDs for labels/commands, while forged empty IDs stay unaddressable: `find_item` rejects empty IDs and `hit_item` skips empty-ID items and otherwise returns the canonical first-match item for the hit ID, so `find_item` and `hit_item` always agree. `find_item`/`hit_item` always return fresh copies.
- `rbos-fb` and WASM renderers emit no commands for zero-area frames and use rounded integer rectangles for deterministic output.
