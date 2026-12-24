# gui_scroll_list

Pure-Redblue scroll view and virtualized list viewport (`gui-018`).

The component keeps scroll math independent of item count: computing the
visible window, scrollbar geometry, and hit testing is O(1) for 100k+ item
collections. Rendering only touches the viewport rows (plus bounded overscan),
never the full collection.

## Targets

- **tui** — fixed-height text viewport with selection marker and UTF-8-safe
  grapheme truncation/padding.
- **rbos-fb** — framebuffer command stream (`render_rbos_fb`,
  `render_rbos_fb_virtual`).
- **wasm** — the same deterministic command stream with target `"wasm"`
  (`render_wasm`, `render_wasm_virtual`).

## State model

A state value is a plain record:

| Field | Meaning | Normalized range |
|---|---|---|
| `total` | total number of items | `0 .. 1_000_000_000` |
| `height` | visible rows | `0 .. 1_000` |
| `scroll_top` | top visible item index | `0 .. max(0, total - height)` |
| `selected` | selected item index or `nothing` | `0 .. total - 1` or `nothing` |
| `overscan` | extra rendered rows above/below | `0 .. 100` |
| `row_height` | framebuffer pixels per row | `1 .. 100_000` |

Every entry point normalizes its state with `clamp_state`, so negative,
fractional, non-numeric, missing, or oversized fields cannot break layout or
trigger unbounded loops. State updates return fresh records and never mutate
the input record.

## Viewport API

- `new_viewport(total, height)`
- `clamp_state(state)`, `max_scroll(state)`
- `scroll_to(state, top)`, `scroll_to_item(state, index)`, `scroll_by(state, delta)`
- `page_down(state)`, `page_up(state)`, `scroll_home(state)`, `scroll_to_end(state)`
- `with_total(state, total)`, `with_height(state, height)`, `resize(state, height)`,
  `with_overscan(state, overscan)`, `with_row_height(state, row_height)`
- `visible_range(state)` -> `{start, stop, count, first, last}` (stop exclusive)
- `render_range(state)` -> visible range expanded by bounded overscan
- `visible_indices(state)`, `render_indices(state)`
- `visible_items(items, state)`, `render_items(items, state)`
- `item_at(items, index)` -> `{found, value}`, `item_or(items, index, fallback)`
- `select(state, index)`, `select_and_reveal(state, index)`, `reveal(state, index)`,
  `select_next(state)`, `select_prev(state)`, `move_selection(state, delta)`
- `scrollbar(state)` -> `{needed, track, thumb_start, thumb_size, ratio}`
- `index_at_y(state, y)`, `y_for_index(state, index)` (pixel hit testing)
- Text helpers: `safe_text`, `sanitize_line`, `fit_text`, `truncate_text`,
  `text_width`, `spaces`, `marker_text`

## Render API

- `tui_rows`, `tui_rows_with`, `tui_rows_virtual`, `tui_rows_virtual_with`
- `render_tui`, `render_tui_with`, `render_tui_virtual`, `render_tui_virtual_with`
- `render_rbos_fb`, `render_rbos_fb_virtual`, `fb_frame`
- `render_wasm`, `render_wasm_virtual`, `wasm_frame`

TUI rows are grapheme-aware: widths count Unicode grapheme clusters and never
slice byte offsets, so multi-byte UTF-8 text is padded/truncated without
producing invalid text. Labels are sanitized to a single line (CR/LF/TAB become
spaces).

Framebuffer and WASM frames return:

```
{target, width, height, total, visible_count, commands}
```

Commands use primitive operations: `push_clip`, `pop_clip`, `fill_rect`, and
`draw_text`. Zero or negative layout dimensions emit no rectangle commands.

Layout records accept optional fields (all sanitized): `x`, `y`, `width`,
`padding`, `gap`, `scrollbar_width`, `scrollbar`, `marker`, `background`,
`row_background`, `alternate_background`, `selected_background`, `text_color`,
`selected_text_color`, `scrollbar_track_color`, `scrollbar_thumb_color`.
