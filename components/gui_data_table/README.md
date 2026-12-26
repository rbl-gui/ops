# gui_data_table

Pure-Redblue sortable data table and expandable treegrid (`gui-019`) with
sticky headers for TUI, `rbos` framebuffer, and WASM command-stream targets.

The table viewport is immutable: every state transition returns a fresh state
record, rows and columns are never mutated, and rendering only materializes
visible rows plus the rows needed to flatten expanded branches.

## Targets

- **tui** — sanitized display-width-aware text header and body lines with
  selection marker, tree indentation, expand/collapse glyphs, and
  sort-direction arrows.
- **rbos-fb** — framebuffer command stream via `render_rbos_fb`: sticky header
  draw commands, clipped body rows, and a body-only scrollbar.
- **wasm** — the same deterministic command stream with target `"wasm"` via
  `render_wasm`.

## Data model

Columns are records or plain text labels:

```
{key: "name", title: "Name", width: 16, sortable: yes, align: "left"}
```

Sanitized columns clamp widths to `1..64`, alignment to `left|right|center`,
and default to a single `Column 1` column when malformed or empty. Duplicate
keys (including generated fallback keys) are disambiguated with `_2`, `_3`,
and so on so `column_index` and sorting always target one unambiguous column.

Rows can be:

- a list of cell values (`["Ada", 36]`),
- a record with fields matching column keys (`{name: "Ada", age: 36}`),
- a record with `cells` or `values` lists,
- a scalar (used for the first column only).

Tree rows may contain a `children` list (or record field `children`). Nodes
with an `id` field keep that id across sorting; otherwise a stable insertion
path string is generated and preserved across sorting. Explicit ids and
paths are bounded to 128 graphemes, and collisions from duplicate ids or
explicit/fallback overlaps receive deterministic `#2`, `#3`, ... suffixes
from original order so identities stay stable under sorting. Expanded ids are
stored as canonical, sanitized text in `state.expanded`.

## State

| Field | Meaning | Normalized range |
|---|---|---|
| `height` | visible body rows (header excluded) | `0 .. 1000` |
| `scroll_top` | first visible body row | `0 .. max(0, total - height)` |
| `selected` | selected visible row index or `nothing` | `0 .. total - 1` or `nothing` |
| `sort_column` | sorted column key or `nothing` | text or `nothing` |
| `sort_dir` | sort direction | `"asc"`, `"desc"`, or `"none"` |
| `expanded` | expanded tree node ids | deduplicated list, max 10000 |
| `header` | sticky header enabled | `yes` or `no` |

Missing, negative, fractional, non-numeric, NaN, infinite, or oversized state
fields are normalized by `clamp_state` and `normalize_to_total`.

## Sorting

`toggle_sort(state, column_key, columns)` cycles `asc -> desc -> none`.
`sort_by(state, column_key, dir, columns)` sets an explicit direction and
`clear_sort(state)` restores insertion order. Sorting uses an iterative merge
sort (`O(n log n)` comparisons) and is stable; it sorts each tree level
independently, compares numbers numerically, text lexicographically, ranks
mixed values deterministically (`number < text < other < nothing/NaN`), and
always leaves missing or NaN cells last. Expanded-set normalization is
bounded and deduplicated in `O(n log n)` time via sorted grouping rather than
repeated linear membership scans.

## Viewport and tree API

- `default_columns`, `sanitize_columns`, `column_index`, `table_natural_width`
- `cell_value`, `row_cells`, `row_children`, `row_id`, `record_field`
- `default_state`, `new_state`, `pack_state`, `clamp_state`
- `normalize_to_total`, `max_scroll`, `visible_range`, `scrollbar`
- `scroll_to`, `scroll_by`, `page_down`, `page_up`, `scroll_home`,
  `scroll_to_end`
- `select`, `select_and_reveal`, `reveal`, `select_next`, `select_prev`,
  `move_selection`, `selected_entry`
- `expand`, `collapse`, `toggle_expand`, `is_expanded_in`, `collapse_all`
- `materialize_entries`, `visible_count`, `viewport_entries`
- `toggle_sort`, `sort_by`, `clear_sort`
- `index_at_y`, `y_for_index`

## Rendering API

- Text helpers: `safe_text`, `sanitize_line`, `spaces`, `text_width`,
  `truncate_text`, `fit_text`, `pad_text`, `cell_text`, `tree_prefix`
- TUI: `tui_header_line`, `tui_body_rows`, `tui_rows`, `render_tui`
- Layout: `sanitize_layout`
- Framebuffer/WASM: `render_rbos_fb`, `render_wasm`, `fb_frame`, `wasm_frame`

Frames return:

```
{target, width, height, header_height, body_height, total, visible_count,
 scroll_top, sort_column, sort_dir, commands}
```

Header commands are emitted before the clipped body and are positioned at the
top of the frame, so the header remains pinned while body rows scroll. Zero or
negative frame dimensions emit no commands. Layout colors must be strict
3/4/6/8-digit hex tokens (`#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa`); invalid,
control-bearing, or non-text colors fall back to validated defaults (or
`#000000` when even the fallback is invalid). Geometry is sanitized with
bounded defaults (`width` 480, `row_height` 16, `padding` 1, `gap` 1,
`scrollbar_width` 6), and `x + width` / `y + height` are clamped so emitted
frame commands never exceed `max_coord_value` (`1000000`).

## Edge cases

- All display measurement uses Unicode grapheme clusters with wcwidth-style
  cell widths: CJK/Hangul/Kana, regional-indicator flags, keycap sequences
  (`[0-9#*]` + optional U+FE0F + U+20E3), and emoji-presentation clusters
  (`Emoji_Presentation`, or `Extended_Pictographic` with U+FE0F) count as 2
  columns; combining/zero-width marks as 0; and text-presentation emoji
  (including U+FE0E) and other clusters as 1. Truncation never emits a partial
  wide cluster; padding fills to the exact cell width.
- `safe_text` is iterative, bounded to 4096 graphemes, caps container nesting
  at depth 4 and 16 items per level, and is safe on cyclic records/lists.
  `sanitize_line` replaces CR/LF/TAB with spaces and maps C0/C1 controls,
  format/bidi characters, and Unicode line/paragraph separators (`U+2028`,
  `U+2029`, NEL, ESC, NUL, zero-width/bidi marks) to `?`. This sanitization is
  applied to cell text, headers, column keys/titles, and row ids.
- Malformed columns/rows/layout/state never crash and never create unbounded
  loops; row materialization caps total entries at `10000`, tree depth at 32,
  per-level input scanning at the remaining entry budget, and expanded IDs at
  `10000`. Cyclic ancestors are materialized once as leaves, so cyclic and
  shared-subtree graphs cannot expand exponentially.
- Selection and scroll positions are clamped after sorting, collapse, or
  resizing, and `selected` becomes `nothing` when the table is empty.
- Rendering and state updates never mutate caller-owned lists or records.
