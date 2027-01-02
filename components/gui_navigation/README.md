# gui_navigation

Pure-Redblue navigation primitives (`gui-021`): a command palette with fuzzy
filtering, nested menus, and reorderable tabs. The same layout and state
models drive TUI text rendering, `rbos` framebuffer command streams, and WASM
command streams.

## Targets

- **tui** — grapheme-aware text rows and strips (`render_tui_palette`,
  `render_tui_menu`, `render_tui_tabs`).
- **rbos-fb** — framebuffer command stream (`render_rbos_fb_palette`,
  `render_rbos_fb_menu`, `render_rbos_fb_tabs`, `*_fb_frame`).
- **wasm** — identical command stream with target `"wasm"`
  (`render_wasm_palette`, `render_wasm_menu`, `render_wasm_tabs`).

All renderers return simple records with `commands` built from primitive
operations (`fill_rect`, `push_clip`, `pop_clip`, `draw_text`). Zero or
negative dimensions emit no drawing commands. Text is never sliced by byte
offset: widths, truncation, padding, and backspace are grapheme-based and all
C0/C1 control and bidi/format characters are neutralized; lines and labels are
capped, colors must be `#RGB` or `#RRGGBB`, and derived draw extents stay within
the coordinate contract.

## Command palette

State: `{query, selected, height, scroll_top, case_sensitive}`. Every entry
point normalizes malformed states; queries are capped at 256 graphemes and
heights at 1000 rows.

- `new_palette(height)`, `clamp_palette(state)`
- `palette_set_query`, `palette_append_text`, `palette_backspace`,
  `palette_clear`, `palette_with_case`
- `fuzzy_score`, `fuzzy_score_with`, `fuzzy_match`
- `fuzzy_filter`, `fuzzy_filter_with` — stable ranking by score; ties keep
  original item order. Supports text, numbers, records with `label`/`title`,
  `nothing`, and empty queries.
- `palette_view(items, state)` -> `{results, count, selected, active,
  scroll_top, height, query, case_sensitive}` with scroll-follow selection.
- `palette_move`, `palette_page`, `palette_select`, `palette_confirm`,
  `palette_selected`
- Rendering: `palette_query_row`, `palette_tui_rows`, `render_tui_palette`,
  `render_rbos_fb_palette`, `render_wasm_palette`, `palette_fb_frame`

Fuzzy matching is case-insensitive by default and rewards prefix, contiguous
runs, and word boundaries while penalizing gaps. Matching is grapheme-safe for
multi-byte UTF-8 input.

## Nested menus

Menu nodes are records `{id, label, enabled, separator, children}` (plain text
nodes and malformed entries are normalized). State is
`{open, path, cursor}` where `path` is the chain of selected child indices and
`cursor` is the highlighted index in the current level; paths are capped at
depth 16 and invalid paths truncate cleanly.

- `new_menu(nodes)`, `clamp_menu_state`, `menu_open`, `menu_close`,
  `menu_toggle`, `menu_node`, `menu_node_selectable`
- `menu_current(nodes, state)` -> current level, normalized selected node,
  cursor, depth, path, ancestors, and normalized state
- `menu_move`, `menu_activate`, `menu_back`, `menu_set_path`, `menu_trail`
- Movement skips disabled entries and separators and clamps at the edges.
  Activation opens submenus or confirms enabled leaves; `menu_back` restores
  the parent cursor.
- Rendering: `menu_row`, `menu_rows`, `render_tui_menu`,
  `render_rbos_fb_menu`, `render_wasm_menu`, `menu_fb_frame`

## Reorderable tabs

Tabs are text or record values (`title`/`label`, optional `closable: no`).
State is `{active, drag, drop}` and all transitions return fresh records.

- `new_tabs`, `clamp_tabs_state`, `tabs_resolve`, `tab_title`, `tab_closable`
- `tab_select`, `tabs_next`, `tabs_prev` (cycling wraps)
- `tabs_start_drag`, `tabs_drag_over`, `tabs_cancel_drag`, `tabs_drop`,
  `tabs_move` — reorder preserves the active tab identity across the move
- `tab_close`, `tab_close_active` — respects `closable: no` and adjusts the
  active index; the last tab closes to an empty strip
- `sanitize_tab_layout`, `tab_geometry`, `tab_at_x` — deterministic tab
  rectangles, overflow detection, and hit testing
- Rendering: `tabs_strip_text`, `render_tui_tabs`, `render_rbos_fb_tabs`,
  `render_wasm_tabs`, `tabs_fb_frame`

## Shared helpers and layouts

- Bounds/text: `clamp_whole`, `flag_or`, `safe_text`, `sanitize_line`,
  `spaces`, `text_width`, `truncate_text`, `fit_text`, `marker_text`,
  `marker_blank`, `tui_row`, `item_label`, `color_or`, `clamp_query_text`
- `sanitize_layout(layout)` normalizes coordinates, frame width, row height,
  padding, gaps, colors, markers, and row caps. `sanitize_tab_layout(layout)`
  additionally bounds `min_tab_width`/`max_tab_width` and tab colors.

Non-finite and huge numeric values are clamped, `nothing`/non-numeric inputs
fall back to safe defaults, and state/list inputs are never mutated.
