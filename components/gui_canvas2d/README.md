# gui_canvas2d

Pure-Redblue 2D software canvas rasterizer (`gui-011`) with line, rectangle,
rounded-rectangle, circle, clipping, and blitting primitives for TUI, `rbos`
framebuffer, and WASM command-stream targets.

The component is fully headless: every draw operation is a pure function that
normalizes its inputs, returns a fresh canvas record, and never mutates the
input canvas or its pixel list.

## Component layout

- `rb.toml` — manifest with targets `tui`, `rbos-fb`, and `wasm`
- `src/gui_canvas2d.rbl` — pure Redblue implementation
- `tests/gui_canvas2d_test.rbl` — unit, edge-case, and target integration tests

## Canvas model

A canvas is a plain record:

```redblue
{
  width: 320,
  height: 200,
  pixels: ["", "#ff0000", ...],   // row-major, length == width * height
  clip: {x: 0, y: 0, width: 320, height: 200},
  clip_stack: []
}
```

- Pixels are normalized `#rrggbb` strings; `""` means transparent.
- `#rgb` shorthand is expanded and uppercase hex is normalized to lowercase.
- `transparent`, `none`, `""`, and `nothing` are transparent/erasing colors.
- Invalid colors are ignored for draw calls (no-op), while transparent colors
  erase pixels when painted.
- Coordinates are sanitized and floored. Rectangles are half-open:
  `[x, x + width) x [y, y + height)`.
- Negative or zero dimensions are empty and never draw.
- Dimensions are capped at `4096`; canvases whose area would exceed
  `1,000,000` pixels are rejected as `0 x 0` to keep loops and allocations
  bounded.
- Line rasterization uses Liang-Barsky clipping plus Bresenham with a bounded
  step guard, so offscreen or extreme finite coordinates cannot loop forever.

## API

### Construction and helpers

- `new_canvas(width, height)`, `new_canvas_filled(width, height, color)`
- `sanitize_canvas(canvas)`, `canvas_bounds(canvas)`
- `is_finite_number(value)`, `clamp_whole(value, fallback, least, most)`,
  `sanitize_float(value, fallback, least, most)`
- `sanitize_color(value)`, `color_or(value, fallback)`, `is_color(value)`,
  `is_transparent(value)`
- `sanitize_rect(value)`, `make_rect(x, y, width, height)`, `rect_is_empty`,
  `rect_contains`, `rect_contains_point`, `rect_intersects`, `intersect_rects`
- `blank_pixels(count)`

### Pixel access and fills

- `get_pixel(canvas, x, y)`, `set_pixel(canvas, x, y, color)`
- `pixel_index(canvas, x, y)`, `in_bounds(canvas, x, y)`, `in_clip(canvas, x, y)`
- `clear(canvas, color)` / `canvas_fill(canvas, color)` — fills the whole canvas
  and resets the clip to full bounds
- `fill_rect(canvas, x, y, width, height, color)`
- `stroke_rect(canvas, x, y, width, height, color)`
- `stroke_rect_with(canvas, x, y, width, height, thickness, color)`

### Lines

- `draw_line(canvas, x1, y1, x2, y2, color)`
- `stroke_line(...)`, `line(...)` — aliases of `draw_line`

### Rounded rectangles

- `fill_rounded_rect(canvas, x, y, width, height, radius, color)`
- `stroke_rounded_rect(canvas, x, y, width, height, radius, thickness, color)`
- `rounded_rect(...)` — alias of `fill_rounded_rect`
- `rounded_contains(px, py, x, y, width, height, radius)`
- Radius is clamped to `0 .. floor(min(width, height) / 2)`.

### Circles

- `fill_circle(canvas, cx, cy, radius, color)`
- `stroke_circle(canvas, cx, cy, radius, thickness, color)`
- `circle(...)`, `draw_circle(...)` — aliases of `fill_circle`
- `outline_circle(canvas, cx, cy, radius, color)` — 1px outline
- Radius `0` fills the center pixel; negative or non-finite radii are no-ops.

### Clipping

- `set_clip(canvas, rect)` — replace the active clip intersected with canvas
- `with_clip(canvas, rect)` / `clip_rect(canvas, rect)` — intersect current clip
- `push_clip(canvas, rect)`, `pop_clip(canvas)` — nested clip stack
- `reset_clip(canvas)` / `clear_clip(canvas)`, `clip_of(canvas)`
- All raster operations and blits respect both the clip and canvas bounds.

### Blitting

- `blit(dest, source, dx, dy)` — copy the full source onto dest at `(dx, dy)`;
  transparent source pixels are skipped (source-over)
- `blit_region(dest, source, sx, sy, sw, sh, dx, dy)` / `copy_rect(...)`
- Destination clipping applies; out-of-bounds source regions are ignored.
- Source records are never mutated, including when `dest` and `source` alias.

## Targets

### TUI

- `tui_rows(canvas)` — rows of `"#"` / `" "`
- `tui_rows_with(canvas, on_glyph, off_glyph)` — custom glyphs (`█`, `·`, etc.)
- `render_tui(canvas)`, `render_tui_with(canvas, on_glyph, off_glyph)`
- Empty canvases render as `""`; glyphs are handled as single graphemes so
  multibyte UTF-8 is never byte-sliced.

### rbos framebuffer and WASM command streams

- `sanitize_layout(layout, canvas)` normalizes `{x, y, width, height, background}`
- `render_rbos_fb(canvas, layout)` and `fb_frame(canvas, layout)` emit a frame
  with target `"rbos-fb"`
- `render_wasm(canvas, layout)` and `wasm_frame(canvas, layout)` emit the same
  deterministic frame with target `"wasm"`
- `render_frame(target, canvas, layout)` is the shared builder

Each non-empty frame contains commands:

1. `{op: "push_clip", x, y, width, height}`
2. optional `{op: "fill_rect", ..., color}` when a background color is given
3. `{op: "blit", x, y, width, height, pixels}` carrying the rasterized pixels
4. `{op: "pop_clip"}`

Zero-size frames return an empty command list.
