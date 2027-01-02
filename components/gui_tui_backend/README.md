# gui_tui_backend

Pure-Redblue ANSI terminal cell-buffer diff renderer and box-drawing compositor (`gui-013`).

The component models a terminal screen as a bounded, plain-record cell buffer,
diffs consecutive frames into minimal run patches, composes styled boxes and
panels, and translates the same frame diff into deterministic command streams
for framebuffer and WASM hosts.

## Targets

- **tui** — ANSI SGR/CUP patch rendering (`render_patch`, `render_ansi`,
  `render_full_ansi`), plain rows (`render_rows`, `render_tui`), and a
  stateful terminal presenter (`new_terminal`, `present`, `terminal_present`).
- **rbos-fb** — framebuffer command stream with clipping, layout offset,
  background fill, clears, and style-segmented print commands
  (`render_rbos_fb`, `fb_frame`).
- **wasm** — the same deterministic command stream tagged `"wasm"`
  (`render_wasm`, `wasm_frame`, `wasm_command_stream`).

## Safety and normalization

Every public entry point accepts untrusted input and normalizes it:

- Numbers: non-numbers, NaN, infinities, and out-of-range values are clamped
  or replaced by fallbacks. Dimensions cap at `4096`, cells at `250000`,
  coordinates at `1000000`, text at `4096` codepoints/graphemes, glyphs at
  `16` codepoints, and panel padding at `64` — bounding all loops and
  allocations.
- Text: grapheme-indexed with display-width awareness. Wide CJK/fullwidth/
  emoji glyphs occupy two columns with continuation cells; zero-width and
  format-control characters are rejected or stripped. No byte slicing or
  mutation of input buffers/records occurs.
- ANSI: `strip_ansi` implements the ECMA-48 escape state machine (CSI, OSC,
  DCS/SOS/PM/APC with BEL/ST/CAN/SUB, 8-bit C1 controls, intermediate/final
  bytes) and removes unsafe C0/C1/DEL controls. Output and scan work are capped.
- Injection: cell glyphs are allowlisted/control-free, so neither ANSI patches
  nor rbos/WASM `print` commands can emit terminal escape sequences.
- Geometry: rectangles are half-open and clipped; zero-size and negative
  dimensions are no-ops; buffer resizing preserves overlap and pads blanks;
  framebuffer/WASM frames clear stale pixels when the buffer shape changes.

## Core API

- Colors: `sanitize_color`, `is_color`, `color_or`, `sanitize_cell_color`
- Geometry: `sanitize_rect`, `make_rect`, `rect_is_empty`, `rect_contains`
- Text/glyphs: `safe_text`, `sanitize_line`, `sanitize_glyph`, `text_width`,
  `truncate_text`, `slice_graphemes`, `spaces`, `strip_ansi`,
  `ansi_visible_width`
- Cells: `blank_cell`, `make_cell`, `make_cell_styled`, `sanitize_cell`,
  `cell_equal`, `sgr_for`, `sgr_reset`, `cursor_to`
- Buffers: `empty_buffer`, `new_buffer`, `new_buffer_filled`,
  `sanitize_buffer`, `buffer_is_empty`, `cell_at`, `set_cell`, `fill_rect`,
  `fill_rect_with`, `draw_text`, `clear_buffer`, `clear_buffer_with`,
  `resize_buffer`, `render_rows`, `render_tui`
- Diff/ANSI: `diff_cells`, `diff_runs`, `diff_stats`, `render_patch`,
  `render_ansi`, `render_full_ansi`
- Terminal state: `new_terminal`, `present`, `terminal_present`
- Boxes/panels: `sanitize_box_style`, `box_chars`, `draw_box`,
  `draw_box_with`, `draw_panel`, `normalize_align`
- Target streams: `sanitize_layout`, `render_target`, `render_rbos_fb`,
  `render_wasm`, `fb_frame`, `wasm_frame`, `wasm_command_stream`

## Tests

Run the unit, edge-case, security-hardening, and integration suite with:

```sh
cd components/gui_tui_backend
rb test tests/gui_tui_backend_test.rbl
```
