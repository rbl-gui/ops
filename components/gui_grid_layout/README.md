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
input. Column and row counts are capped at 64 tracks.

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
  count, placed_count
}
```

Fractional `fr` tracks split the remaining space after fixed and auto tracks
and gaps. Rounding remainders are distributed one pixel at a time from the
first `fr` track onward, so the sum of track sizes never exceeds the available
integer space.

## Rendering API

- `tui_lines(layout, options)`, `render_tui(layout, options)`
- `render_rbos_fb_layout(layout, style)`, `render_rbos_fb(container, def, items, style)`
- `render_wasm_layout(layout, style)`, `render_wasm(container, def, items, style)`
- `fb_frame`, `wasm_frame`
- `item_at_point(layout, x, y)`, `item_index_at_point(layout, x, y)`

Frames return:

```
{target, width, height, item_count, placed_count, commands}
```

Commands are `fill_rect`, `push_clip`, `pop_clip`, and `draw_text`. Zero or
negative container sizes emit no commands. TUI and text rendering count Unicode
grapheme clusters and never slice UTF-8 bytes. All functions return fresh
records and never mutate inputs.
