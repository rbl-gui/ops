# gui_widget_input

Pure-Redblue single-line and multi-line text input model (`gui-017`).

The model stores text as Unicode codepoints (never raw byte offsets), so
multi-byte UTF-8 sequences such as CJK ideographs and emoji are moved over,
selected, and deleted as single characters. Line endings are normalized on
input (`\r\n` and `\r` become `\n`; single-line inputs replace line breaks and
tabs with spaces). Every operation is pure: it returns a fresh state record and
never mutates the previous state or its history lists.

## Targets

- **tui** — `render_tui`, `tui_rows`: fixed-size rows, horizontal caret
  scrolling, vertical line scrolling, and space padding.
- **rbos-fb** — `render_rbos_fb`, `fb_frame`: clipped framebuffer command stream
  (`push_clip`, `fill_rect`, `draw_text`, `pop_clip`).
- **wasm** — `render_wasm`, `wasm_frame`: the same deterministic command stream
  with target `"wasm"`.

## State model

`create(initial_text, multiline, max_length)` returns `{ok, state}`. State is a
plain record:

| Field | Meaning |
|---|---|
| `multiline` | `yes` or `no` |
| `text` | normalized text (bounded by `max_length` and the hard cap) |
| `caret` | codepoint offset `0..text length` |
| `anchor` | selection anchor codepoint offset; selection exists when `anchor != caret` |
| `preferred_col` | remembered column for vertical movement, or `-1` |
| `max_length` | codepoint limit; values `<= 0` mean the hard cap (`100000`) |
| `history_limit` | maximum undo/redo entries (`0..256`, default `100`) |
| `undo`, `redo` | snapshot stacks of `{text, caret, anchor}` |
| `scroll_line` | first visible line hint for rendering |

All entry points sanitize malformed records, non-finite/negative/fractional
numbers, missing fields, and oversized values before use. All loops are bounded
by the state limits and history caps.

## Editing API

- `insert(state, value)`, `replace_selection(state, value)`, `type_char(state, ch)`
- `insert_newline(state)`, `insert_tab(state)`
- `backspace(state)`, `delete(state)`, `delete_forward(state)`, `delete_word_backward(state)`
- `undo(state)`, `redo(state)`, `can_undo(state)`, `can_redo(state)`
- `set_text(state, value)`, `clear(state)`
- `with_history_limit(state, limit)`

Every edit returns `{ok, changed, state}`. No-op edits do not push undo entries,
and a new edit clears the redo stack.

## Caret and selection API

- `selection_range(state)` -> `{start, finish, length, has_selection}`
- `selected_text(state)`, `has_selection(state)`
- `set_caret(state, position, extend)`, `select_range(state, start, end)`,
  `select_all(state)`, `clear_selection(state)`
- `move_left`, `move_right`, `move_up`, `move_down`, `move_home`, `move_end`,
  `move_doc_start`, `move_doc_end`, `move_word_left`, `move_word_right`
  (each takes `(state, extend)`)
- `apply_key(state, key, extend)` maps navigation/editing keys to the model
- `line_col_at(state, offset)` / `offset_to_line_col(state, offset)` ->
  `{line, column, line_start, line_end}`
- `offset_for_line_col(state, line, column)`, `line_count(state)`,
  `lines(state)`, `line_text(state, line_index)`, `byte_offset(state, offset)`

Caret and selection offsets are Unicode codepoint indices. `byte_offset` exposes
the UTF-8 byte offset for callers integrating with byte-oriented buffers.

## Rendering API

- `render_tui(state, width, height)` -> text rows joined by `\n`
- `tui_rows(state, width, height)` -> list of padded rows
- `render_rbos_fb(state, layout)`, `fb_frame(state, layout)`
- `render_wasm(state, layout)`, `wasm_frame(state, layout)`

Framebuffer frames return `{target, x, y, width, height, start_line,
caret_line, caret_col, selection_start, selection_end, commands}`. Zero or
negative frame widths/heights emit no commands. Layout colors must be `#RGB`,
`#RRGGBB`, or `#RRGGBBAA`, otherwise defaults are used. Layout coordinates and
dimensions are clamped to bounded ranges so malformed geometry cannot cause
unbounded loops.
