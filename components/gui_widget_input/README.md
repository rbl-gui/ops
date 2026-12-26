# gui_widget_input

Pure-Redblue single-line and multi-line text input model (`gui-017`).

The component provides an immutable editing state with UTF-8 grapheme-safe
carets, selections, insert/delete operations, undo/redo history, and
deterministic TUI, `rbos` framebuffer, and WASM command-stream renderers.

## Targets

- **tui** — fixed-size text rows (`tui_rows`, `tui_view`, `render_tui`,
  `render_tui_line`) with viewport scrolling around the caret.
- **rbos-fb** — framebuffer command stream (`render_rbos_fb`, `fb_frame`).
- **wasm** — the same deterministic command stream with target `"wasm"`
  (`render_wasm`, `wasm_frame`).

## State model

A state value is a plain record:

| Field | Meaning | Normalized range |
|---|---|---|
| `text` | normalized input text (LF newlines) | `0 .. max_length` graphemes |
| `caret` | caret offset in grapheme clusters | `0 .. grapheme_count(text)` |
| `anchor` | selection anchor or `nothing` | `0 .. grapheme_count(text)` or `nothing` |
| `multiline` | multi-line editing enabled | `yes` / `no` |
| `max_length` | grapheme cap (`0` = read-only / accepts no text) | `0 .. 100000` |
| `max_lines` | line cap (`1` minimum for single-line) | `1 .. 1000` |
| `undo` | bounded undo snapshots | up to 100 entries / bounded total text |
| `redo` | bounded redo snapshots | up to 100 entries / bounded total text |

All offsets are Unicode grapheme indices, never byte offsets. Every public
entry point normalizes its input through `clamp_state`, which sanitizes
control/ANSI/bidi characters, truncates by grapheme and line limits, and
bounds history snapshots by both count and total text size (newest snapshots
win). Negative, fractional, missing, malformed, NaN-like, or huge fields are
bounded and can never trigger unbounded loops. State updates return fresh
records and never mutate the input record or its history lists.

Single-line mode converts embedded line breaks to spaces and disables
`newline()`. Text is truncated by grapheme count and line count at the
configured limits. `max_length = 0` is a strict zero-character cap (read-only).
Tabs are preserved in stored text and normalized to spaces for display.

Rendering geometry (`text_width`, `truncate_text`, `fit_text`, TUI rows,
scrolling, caret columns, selections, and framebuffer/WASM command widths)
uses terminal display cells rather than grapheme counts: CJK and emoji occupy
two cells, combining marks and variation selectors are zero-width, and
wide/ZWJ clusters are handled without overflowing the requested width.
Layout color fields accept only validated `#RGB`, `#RGBA`, `#RRGGBB`, or
`#RRGGBBAA` hex values; invalid values fall back to safe defaults.

## Model API

- Construction: `new_input`, `new_single_line`, `new_multi_line`
- Configuration: `with_max_length`, `with_max_lines`, `with_limits`,
  `with_multiline`
- Getters: `text_value`, `caret_value`, `anchor_value`, `is_multiline`,
  `has_selection`, `selection_bounds`, `selection_range`, `selected_text`,
  `copy_selection`, `copy`
- Caret: `move_caret`, `move_left`, `move_right`, `move_up`, `move_down`,
  `move_home`, `move_end`, `caret_position`, `position_to_index`
- Selection: `select`, `select_range`, `select_all`, `clear_selection`,
  `extend_caret`, `extend_left`, `extend_right`, `extend_up`, `extend_down`,
  `extend_home`, `extend_end`
- Lines: `line_count`, `line_spans`, `line_text`
- Editing: `insert_text`, `insert`, `paste`, `newline`, `backspace`,
  `delete_forward`, `delete_selection`, `cut`, `set_text`, `load_text`,
  `replace_all`
- History: `undo`, `redo`, `can_undo`, `can_redo`, `clear_history`,
  `undo_depth`, `redo_depth`
- Text helpers: `safe_text`, `sanitize_line`, `spaces`, `text_width`,
  `truncate_text`, `fit_text`

`insert_text` and `paste` replace the active selection, normalize line endings,
respect `max_length`, and record one undo snapshot per text change. Undo/redo
restores the exact text, caret, and selection anchor.

## Render API

- TUI: `compute_view`, `tui_rows`, `tui_view`, `render_tui`,
  `render_tui_line`
- Framebuffer / WASM: `build_frame`, `render_rbos_fb`, `render_wasm`,
  `fb_frame`, `wasm_frame`, `sanitize_layout`

TUI rows are grapheme-aware and padded/truncated to the requested width, with
horizontal scrolling that keeps the caret visible. `tui_view` also returns
caret screen coordinates, viewport offsets, and selection bounds.

Framebuffer and WASM frames return:

```
{target, width, height, line_count, caret_row, caret_col,
 top_line, scroll_col, selection_start, selection_end, commands}
```

Commands use primitive operations: `fill_rect`, `push_clip`, `draw_text`, and
`pop_clip`. Selection highlights are emitted before text segments (with
selected text using `selection_text_color`), and the caret is a bounded
`fill_rect` inside the clipped content area. Zero or negative frame dimensions
emit no commands; padding that consumes the content area emits only background
and clip commands.

Layout records accept optional sanitized fields: `x`, `y`, `width`,
`height`, `padding`, `cursor_width`, `show_caret`, `show_selection`,
`hint`, `background`, `text_color`, `selection_background`,
`selection_text_color`, `caret_color`, `hint_color`.
