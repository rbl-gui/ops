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

TUI rows are grapheme- and terminal-cell-aware: widths count terminal display
cells (CJK and emoji wide glyphs are two cells, combining marks are zero) and
never slice byte offsets, so multi-byte UTF-8 text is padded/truncated without
producing invalid text. Labels are sanitized to a single line: CR/LF/TAB and
Unicode line separators become spaces, while C0/C1 controls, ESC/CSI/OSC
sequences, bidi overrides, noncharacters, and UCD Default_Ignorable code
points (including U+034F COMBINING GRAPHEME JOINER) are stripped;
context-validated ZWJ and presentation selectors are preserved.
Text processing is bounded before grapheme segmentation, malformed UTF-8 is
validated and stripped before sanitization, long inputs are sanitized in
bounded streaming chunks so stripped-control prefixes cannot hide trailing
visible text, wide East Asian and emoji
script blocks count as two cells, and valid emoji/script ZWJ sequences are
preserved within bounded chains. `clean_utf8_bytes` rejects non-numeric,
fractional, or out-of-range elements, caps input length at `16384` bytes before
scanning, and applies terminal/text sanitization to the repaired text.
Virtual label callbacks that are non-callable or throw degrade to blank labels.

List text coercion accepts at most `32` items and `512` characters of scalar
values. Record coercion is quarantined until Redblue exposes an atomic field
count/size bound: Redblue v0.49.1 has no raw record field-count primitive, and
enumerating `keys(record)` would materialize every field before any cap could
be enforced. See `docs/ledger/gui_scroll_list.md` (`[BLOCKED_BY_CORE]`).
`coerce_text_limited` requires a finite whole non-negative limit (failing
closed to `""` on malformed, fractional, or negative limits) and fails closed
to `""` for text longer than the `2,000,000`-character sanitizer ingress
ceiling; the top-level sanitizer enforces the same ingress ceiling. Scalar
container probes measure each element with a bounded slice (at most the
`512`-character cap plus one) before summing, and label cost probes use the same
bounded length check, so oversized untrusted elements fail closed without a
full length scan.

Framebuffer dimensions are capped (maximum height `16384`, maximum area
`16777216` pixels); row heights are scaled to fit the capped frame so every
reported visible row is painted inside the clip and the framebuffer scrollbar
matches `scrollbar(state)` row geometry. `frame_geometry(state, layout)` exposes
the effective capped width, height, and row height, and
`index_at_y_in_layout` / `y_for_index_in_layout` hit-test against that same
capped geometry using screen-absolute `y` coordinates offset by `layout.y`
(matching the emitted frame commands); hit testing validates against the
nominal rendered row extent (`height * row_height`) so frame-bottom slack is
not reported as the last item. `index_at_y` / `y_for_index` use the default
layout. A frame-wide text character budget is distributed across the visible
rows so every row is populated while aggregate `draw_text` payloads stay
bounded even for dense grapheme clusters; row budget accounting reports a
single canonical charge consistent with the capped sanitizer, so quarantined
records cost zero and scalar lists charge only their produced characters.
Layout colors must be `#RGB`, `#RRGGBB`, or `#RRGGBBAA` hexadecimal values or
they fall back to defaults. Virtual label callbacks are invoked only for
actually visible rows; overscan never triggers off-screen callbacks or
sanitization.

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
