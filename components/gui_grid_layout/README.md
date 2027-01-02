# gui_grid_layout

Pure-Redblue 2D grid layout engine (`gui-004`).

`gui_grid_layout` resolves declarative column and row tracks (`px`, `fr`, and
`auto`), item spans, gaps, padding, and row/column auto-placement into
deterministic integer rectangles. It then renders those rectangles to TUI text
lines, an `rbos` framebuffer command stream, or a WASM command stream.

## Targets

- **tui** — grapheme-aware text grid (`tui_lines`, `render_tui`, `item_at_point`)
- **rbos-fb** — framebuffer command stream (`render_rbos_fb`, `fb_frame`)
- **wasm** — identical deterministic stream with target `"wasm"` (`render_wasm`, `wasm_frame`)

## Tracks

Tracks are listed in `columns` and `rows`. A track may be:

- a number: fixed pixels (`100`)
- a text track: `"100px"`, `"120"`, `"2fr"`, `"auto"`
- a record: `{kind: "fr", value: 2}`, `{fr: 2}`, `{kind: "px", value: 100}`,
  `{px: 100}`, or `{kind: "auto", min: 20}`

Track normalization (`sanitize_track`, `parse_track_text`) clamps negative
values, rejects NaN/Inf/nil, and falls back to a single `fr` track for malformed
input. Column and row counts are capped at 64 tracks. Track text inputs are
capped at 4096 code points (`max_track_text_length()`); numeric literals with
309+ integer digits (beyond IEEE-754 double range, such as long `px`, `fr`, or
bare integer literals) saturate safely to the domain maxima (`1000000` px,
`10000` fr) instead of overflowing to infinity and falling back to 0 or 1.

## Grid definition

A grid definition is a plain record:

| Field | Meaning | Default |
|---|---|---|
| `columns` / `cols` | column track list | `[1fr]` |
| `rows` | row track list | `[auto]` |
| `column_gap` / `col_gap` / `gap` | horizontal gap in px | `0` |
| `row_gap` / `gap` | vertical gap in px | `0` |
| `padding` | uniform px, `[v, h]`, `[t, r, b, l]`, or `{top,right,bottom,left}` | `0` |
| `flow` | `"row"` or `"column"` auto-flow | `"row"` |

## Items

An item is a record with optional fields:

| Field | Meaning |
|---|---|
| `col`, `row` | explicit 0-based grid cell, or `nothing` for auto-placement |
| `col_span`, `row_span` | positive span, capped at 32 and at track remaining size |
| `label`, `text` | text drawn by renderers |
| `background`, `color` | per-item colors |
| `content_width`, `content_height` | intrinsic size used by `auto` tracks |

Items are capped at 512. Explicitly placed items reserve their cells first;
then remaining items are auto-placed in input order with bounded scanning.
Auto-placement candidates reject spans that would cross a trailing grid edge
(wrapping to the next row/column) instead of silently shrinking the span.
Items that cannot fit are emitted with `placed = no`, `overflow = yes`, and a
zero-sized rectangle instead of looping unboundedly or crashing.

## Layout API

- `sanitize_track`, `parse_track_text`, `sanitize_padding`, `sanitize_grid`
- `sanitize_item`, `sanitize_items`, `make_grid`, `make_item`
- `resolve_tracks(tracks, available, gap, intrinsic)` -> `{sizes, offsets, total, gap}`
- `place_items(items, columns, rows, flow)` -> placement list
- `layout_grid(container, definition, items)` -> layout result:

```
{
  container: {x, y, width, height},
  content: {x, y, width, height},
  columns: {count, tracks, sizes, offsets, total, gap},
  rows: {count, tracks, sizes, offsets, total, gap},
  items: [{index, col, row, col_span, row_span, x, y, width, height,
           label, background, color, placed, overflow}],
  item_indices,
  count, placed_count, flow, placement_work, placement_budget_hit
}
```

Fractional `fr` tracks split the remaining space after fixed and auto tracks
and gaps. Rounding remainders are distributed one pixel at a time from the
first `fr` track onward, so the sum of track sizes never exceeds the available
integer space.

## Rendering API

- `tui_lines(layout, options)`, `tui_lines_info(layout, options)`, `render_tui(layout, options)`
- `max_tui_width()` (`160`) and `max_tui_height()` (`64`) are explicit TUI
  bounds. `tui_lines_info` returns `{lines, width, height, requested_width,
  requested_height, max_width, max_height, truncated, truncated_width,
  truncated_height}` so callers can detect when a larger layout was clamped
  instead of silently receiving a shorter/truncated grid.
- `render_rbos_fb_layout(layout, style)`, `render_rbos_fb(container, def, items, style)`
- `render_wasm_layout(layout, style)`, `render_wasm(container, def, items, style)`
- `fb_frame`, `wasm_frame`
- `item_at_point(layout, x, y)`, `item_index_at_point(layout, x, y)`

Frames return:

```
{target, width, height, item_count, placed_count, visible_count, commands}
```

Metadata fields are distinct:

- `item_count`: total layout item entries considered (capped at `512`).
- `placed_count`: entries carrying `placed = yes` before geometry clipping.
- `visible_count`: entries with valid finite geometry that survive container
  clipping and emit item commands (overflow/off-screen entries are counted in
  `item_count` but not here).

All three renderers share one text-box contract: text is inset from the
original item rectangle by `text_padding` plus one pixel on every side when
`border = yes`, then clipped to the visible item and frame rectangle. Text is
anchored at the top of that box; an item whose text-box top is clipped off the
frame omits its text rather than shifting it downward. TUI rows, framebuffer
`draw_text` commands, and WASM commands therefore use identical insets and
clipping for the same layout/style.

Commands are `fill_rect`, `push_clip`, `pop_clip`, and `draw_text`. Zero or
negative container sizes emit no commands. TUI and text rendering sanitize
complete Unicode grapheme clusters and measure/clip them in terminal display
cells (wide CJK/fullwidth/emoji clusters consume two cells; combining marks are
zero-width) without slicing UTF-8 bytes. All functions return fresh records and
never mutate inputs.

## Safety and bounds

- The Redblue runtime does not expose a native wcwidth primitive, so the
  component includes a deterministic scalar width table (zero-width combining
  marks, double-width CJK/fullwidth/emoji) and uses display-cell semantics for
  `text_width`, truncation/fitting, TUI cell placement, and framebuffer text
  clipping. The missing canonical runtime primitive remains tracked as
  `gui-019-display-cell-width` `[BLOCKED_BY_CORE]` in
  `docs/ledger/gui_grid_layout.md`.
- Structural record-to-text coercion is quarantined to `""` for all records
  until the runtime exposes an atomic record field-count/size primitive
  (`gui-018-record-field-count` `[BLOCKED_BY_CORE]` in
  `docs/ledger/gui_grid_layout.md`); bounded list coercion still works.

- Labels and all coercion inputs are capped at 4096 graphemes and at
  `max_text_codepoints_per_grapheme()` (`8`) code points /
  `max_text_bytes_per_grapheme()` (`32`) bytes per grapheme cluster (with a
  bounded 32768-code-point scan window), and neutralized for Unicode `Cc`/`Cf`/`Cs`/`Zl`/`Zp` controls and
  noncharacters, including ESC, NUL, C0/C1 controls, format characters
  (including bidi overrides and tag controls), surrogate code points,
  line/paragraph separators, and every plane's trailing noncharacters. Valid
  emoji ZWJ/VS16/regional-indicator clusters are preserved intact with display
  width 2; dangling or malformed ZWJ sequence markers are stripped.
- The public text cap remains 4096 cells/graphemes, but renderers window
  left-clipped item labels by cell offset up to a bounded 8192-cell combined
  skip+visible window so forged placements whose visible region starts past
  cell 4096 still materialize their visible tail on TUI, rbos-fb, and WASM.
- Colors must be strict hex literals (`#RGB`, `#RGBA`, `#RRGGBB`, `#RRGGBBAA`);
  `is_safe_color` validates them and `color_or` falls back safely instead of
  letting invalid values reach a renderer. `is_valid_item_index` validates
  caller item indices in the deduplicated slot range `[0, 8192]`.
- Caller-supplied item indices are deduplicated to unique internal slots so
  explicit placements and hit-test identities remain stable.
- Auto placement uses a bounded numeric occupancy grid and 2D prefix sums for
  O(1) rectangle queries with a per-item local work bound (`max_placement_work`)
  that counts candidate probes plus pending-list overlap checks; exhausting one
  item cannot poison later cheap placements, while worst-case pending scans
  report `placement_budget_hit = yes`. TUI text cells are cleaned once per item
  and painted in display cells.
- Auto-track intrinsic sizing collects all span constraints, sorts them into a
  canonical order independent of input item order, and jointly water-fills the
  auto tracks so overlapping/spanning items yield order-independent geometry.
- Layout results cache canonical item indices so repeated hit-testing/lookup
  does not rebuild index bitmaps or slice strings per pointer event.
- Numeric/index-taking exported primitives (`utf8_decode_at`, `find_layout_item`,
  `is_valid_item_index`, `clamp_whole`, `clamp_float`, `sanitize_item`, etc.)
  reject or safely default NaN, infinity, string, fractional, and negative
  indices/bounds; `utf8_decode_at` returns `{valid: no, cp: -1, step: 1}` for any
  non-integer, non-finite, or out-of-range byte offset.
- Track text inputs are capped at 4096 code points; decimal literals that exceed
  double precision saturate to the track/fr domain max rather than wrapping to
  fallback values.
- Framebuffer `draw_text` widths and geometry are clamped to visible frame
  bounds and the text cap so emitted commands always match their payload.
- Alternating framebuffer item backgrounds are derived from stable item
  identity (`index`, falling back to input slot), not the post-clipping
  visible-list position, so viewport shifts do not recolor unrelated items.
