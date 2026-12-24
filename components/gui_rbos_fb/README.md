# gui_rbos_fb

Pure-Redblue 32-bit framebuffer target and dirty-rectangle blitter (`gui-014`).
It provides an immutable software framebuffer for both `rbos-fb` (ARGB/RGBA
32-bit packed pixels) and `wasm` command-stream targets, plus a deterministic
ASCII preview for headless/TUI environments.

## Manifest

```toml
name = "gui_rbos_fb"
version = "0.1.0"
license = "MIT"
targets = ["tui", "rbos-fb", "wasm"]
```

## Pixel formats

Packed pixels are integers in `0..4294967295`:

- `rgba`: `0xRRGGBBAA` (red at bits 24..31, alpha at bits 0..7).
- `argb`: `0xAARRGGBB` (alpha at bits 24..31, blue at bits 0..7).

Colour inputs accepted by `pack_color(value, format, fallback)`:

- Packed integer (interpreted using the requested format).
- Record `{r, g, b, a}` with channels clamped to `0..255` (`a` defaults to 255).
- Record `{rgb: packed}`? Not required; use integers or channels.
- Hex strings: `#RGB`, `#RGBA`, `#RRGGBB`, `#RRGGBBAA`. Four and eight digit
  strings are decoded in the target format order: `#ARGB` / `#AARRGGBB` for
  `argb`, `#RGBA` / `#RRGGBBAA` for `rgba`. Alpha defaults to 255.
- Named colours (`black`, `white`, `red`, `green`, `blue`, `transparent`,
  `none`).

## Framebuffer model

A framebuffer is a plain record:

```text
{
  width, height, stride, format,
  pixels: [packed int, ...],          // row-major, length width * height
  clip: {x, y, width, height},
  dirty_rects: [{x, y, width, height}, ...]
}
```

All mutating helpers (`fb_set_pixel`, `fb_fill_rect`, `fb_clear`, `fb_blit`,
`fb_blit_region`, `fb_blit_region_replace`, `fb_blit_dirty`,
`fb_blit_dirty_blend`, `mark_dirty`, `clear_dirty`) return a new framebuffer
and never mutate their input. Writes (including `fb_clear`/`fb_fill`/`fb_clear_with`) are clipped by the
framebuffer bounds and its active clip rectangle. Pixels are normalized to
32-bit unsigned values (`0..4294967295`). Dirty rectangles are clipped to
bounds, merged when they overlap or share an edge (diagonal corner contact does
not merge), and capped at `max_dirty_rects_value()`; exceeding the cap collapses
to the union bounding rectangle.

Blending uses deterministic integer fixed-point alpha math. Blitting supports
source-over alpha compositing across formats (RGBA source to
ARGB destination and vice versa), plus a raw `replace` mode. Because the source
snapshot is read before producing the output pixels, self-blits and overlapping
aliasing are safe and deterministic. Edits that do not change any pixel return
the input framebuffer unchanged without rebuilding the pixel list or adding
dirty rectangles.

### Performance ceiling

Redblue lists are immutable and provide no in-place element update, slice, or
splice primitive. Constructing or editing a framebuffer therefore copies
`width * height` list entries in O(n). Mutators use segmented row copies,
inlined pixel validation, no-op elision, and a single-pass dirty blitter to
eliminate redundant passes, but large surfaces are still bound by interpreter
list throughput. The declared hard ceilings (`max_dimension_value()` = 4096,
`max_pixels_value()` = 1,000,000) bound memory and geometry, not latency; prefer
small interactive surfaces until upstream mutable pixel buffers are available
(`[BLOCKED_BY_CORE]`, `docs/ledger/gui_rbos_fb.md`).

## Targets

- `render_tui(fb)` / `tui_rows(fb)`: ASCII preview (`#` opaque-ish, `.`
  partial alpha, space transparent). Custom glyphs are restricted to a single
  safe printable ASCII or curated single-cell symbol grapheme; control, escape,
  format/bidi, combining, whitespace, and wide characters fall back.
- `render_rbos_fb(fb)` / `fb_frame(fb)`: rbos framebuffer descriptor with
  stride, format, bytes per pixel, full pixel storage, dirty rectangles, and
  frame commands.
- `render_wasm(fb)` / `wasm_frame(fb)`: self-contained WASM command stream with
  `fb_create` carrying full initial pixel storage, per-dirty-rect
  `fb_blit_rect` uploads carrying dirty pixels, and `fb_commit`.
- `render_frame(target, fb)` dispatches by target string.

## Example

```redblue
import gui_rbos_fb as fb

let framebuffer = fb.new_framebuffer_with(64, 32, {format: "argb", background: "#000000ff"})
let painted = fb.fb_fill_rect(framebuffer, {x: 8, y: 8, width: 16, height: 16}, "#ff0000c0")
let frame = fb.render_rbos_fb(painted)
```
