# gui_color

Pure-Redblue color engine for GUI components: RGBA/HSLA conversion, CSS-style hex parsing, alpha compositing, WCAG 2.x relative luminance and contrast checks, color manipulation, and deterministic TUI / `rbos` framebuffer / WASM command-stream palette rendering.

## Features

- Canonical RGBA records `{r, g, b, a}` with channels `0..255` and alpha `0..1`.
- Canonical HSLA records `{h, s, l, a}` with hue wrapped to `[0, 360)`, saturation/lightness/alpha in `0..1`.
- Hex parsing for `#RGB`, `#RGBA`, `#RRGGBB`, `#RRGGBBAA` with optional `#`/`0x` prefix, case-insensitive, whitespace-tolerant.
- Source-over alpha blending, mixing, premultiplication, and color ramps.
- WCAG relative luminance, contrast ratio, AA/AAA threshold helpers, and readable foreground selection.
- TUI 24-bit ANSI swatches, `rbos-fb` and `wasm` palette command streams with clipping and bounded layouts.
- Defensive sanitization for malformed, missing, negative, oversized, and non-finite inputs.

## Targets

| Target | Entry points |
|---|---|
| Headless / utilities | `parse_hex`, `rgba`, `hsla`, `hsla_to_rgba`, `rgba_to_hsla`, `blend`, `contrast`, `to_hex` |
| TUI | `ansi_bg`, `ansi_fg`, `tui_swatch`, `tui_cell`, `render_tui`, `render_tui_palette` |
| `rbos-fb` | `render_rbos_fb`, `fb_frame`, `build_frame` |
| WASM | `render_wasm`, `wasm_frame` |

## Example

```redblue
import gui_color as gc
let c = gc.parse_hex("#2b6cb0")
let fg = gc.readable_foreground(c)
expect gc.contrast(fg, c) >= 4.5 to be yes
let frame = gc.render_rbos_fb(["#2b6cb0", "#e6edf3"], {width: 80})
```

## License

MIT
