# gui_data_table

Sortable data table and expandable TreeGrid with sticky headers for TUI,
rbos framebuffer, and WASM command-stream targets (`gui-019`).

## Features

- Column definitions with labels, widths, alignment, and sortability.
- Flat rows or nested TreeGrid rows with children and depth-first expansion.
- Stable, case-insensitive sorting over numbers, text, booleans, and nil
  (numbers before text before booleans before nil; mixed types never error).
- Substring filtering across row ids and cell values, keeping ancestors of
  matching descendants visible.
- Selection movement, scroll clamping, resize, and reveal behavior.
- Sticky headers in TUI text rows, rbos framebuffer frames, and WASM frames.
- UTF-8-safe truncation via grapheme-aware `text.slice` (never byte slicing).
- Bounded normalization: row count, tree depth, columns, frame dimensions,
  and pixel area are capped; negative/zero sizes and non-finite values are
  sanitized.

## Modules and API

State is an immutable record containing columns, rows, sort state, expanded
ids, selected id, viewport height, and layout defaults. Every entry point
sanitizes inputs and returns fresh values without mutating the caller's data.

- `create(columns, rows)` -> `{ok, state}` or `{ok: no, error}`
- `set_sort(state, key, desc)`, `sort_by(state, key)`, `clear_sort(state)`
- `toggle_expand(state, id)` -> `{ok, expanded, state}`, `expand`, `collapse`
- `set_filter(state, text)`
- `select(state, id)`, `move_selection(state, delta)`
- `scroll_to`, `scroll_by`, `scroll_home`, `scroll_to_end`, `with_height`, `resize`
- `flatten_visible(state)`, `visible_range(state)`, `row_count(state)`
- `tui_rows(state, width)`, `tui_text(state, width)`, `render_tui(state, width)`
- `render_rbos_fb(state, layout)`, `fb_frame(state, layout)`
- `render_wasm(state, layout)`, `wasm_frame(state, layout)`
- `row_at_y(state, y, layout)`, `frame_geometry(state, layout)`
- Helpers: `sanitize_state`, `sanitize_layout`, `is_hex_color`, `cell_text`,
  `display_width`, `text_width`, `is_finite_number`, `clamp_whole`

## Frames

Framebuffer and WASM renders emit command lists using primitive operations
`push_clip`, `pop_clip`, `fill_rect`, and `draw_text`:

```
{target, width, height, total, visible_count, commands, sticky_header}
```

The header is painted at the frame origin on every frame regardless of
`scroll_top`; body rows are clipped to the viewport and capped by frame
dimensions and the 16M pixel area budget. Zero or negative widths emit no
commands.
