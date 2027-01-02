# gui_color

Pure-Redblue color engine for GUI components: RGBA/HSLA conversion, CSS-style hex parsing, alpha compositing, WCAG 2.x relative luminance and contrast checks, color manipulation, and deterministic TUI / `rbos` framebuffer / WASM command-stream palette rendering.

## Features

- Canonical RGBA records `{r, g, b, a}` with channels `0..255` and alpha `0..1`.
- Canonical HSLA records `{h, s, l, a}` with hue wrapped to `[0, 360)`, saturation/lightness/alpha in `0..1`.
- Hex parsing for `#RGB`, `#RGBA`, `#RRGGBB`, `#RRGGBBAA` with optional `#`/`0x` prefix, case-insensitive, ASCII-space padding tolerant. Control characters (`Cc`), format characters (`Cf`), and line/paragraph separators (`U+2028`/`U+2029`) are rejected anywhere in the input, including leading/trailing form-feed, tab, newline, and C1 controls.
- Source-over alpha blending, premultiplied-alpha mixing/ramps, premultiplication, and quantized transitive color equality.
- WCAG relative luminance, contrast ratio, AA/AAA threshold helpers, and readable foreground selection. All contrast APIs share source-over alpha semantics: foreground colors are composited over the background (with opaque black as the default base).
- TUI 24-bit ANSI swatches, `rbos-fb` and `wasm` palette command streams with clipping and bounded layouts.
- Defensive sanitization for malformed, missing, negative, oversized, and non-finite inputs.
- `is_color` shares the strict `parse_color_shape`/`normalize_color` contract (canonical RGBA/HSLA records, alpha aliases, missing-alpha RGB records, RGB lists, and hex strings); `is_canonical_color` is the narrower canonical RGBA-record predicate.
- `sanitize_layout.text_color` is used as a contrast-checked label foreground preference in `build_frame` (falls back to automatic readable black/white when it fails WCAG AA).
- `clamp_whole` returns the nearest whole number inside `[least, most]`; when the interval contains no integer it deterministically returns the nearest outside integer (ties round toward positive infinity).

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

## Layout and target semantics

- `build_frame` whitelists the documented command-stream targets (`rbos-fb`, `wasm`) and reports any other target as `invalid`; `render_rbos_fb` / `render_wasm` produce a bounded command stream (`fill_rect`, `push_clip`, `draw_text`, `pop_clip`) with viewport clipping. Layout numeric fields are clamped to hard bounds: `x`/`y` `±1_000_000`, `width` `0..4096`, `height` `0..65536`, `padding`/`gap` `0..64`, `swatch_width`/`swatch_height` `0..256`, `columns` `1..256`. Palette emission is capped at 256 colors, total frame commands are capped at 515 (`fill_rect` + `push_clip` + at most 512 swatch/label commands + `pop_clip`), and emitted `draw_text` payloads are capped at 65536 UTF-8 bytes; non-finite/`1e308`/malformed numeric inputs fall back or clamp deterministically. They do not bind a native framebuffer or WASM ABI yet (tracked in `docs/ledger/gui_color.md`).
- `render_tui` honors `width` as a hard display-column clip, along with `columns`, `swatch_width`, `gap`, and `show_labels`. It caps output at 64 lines, 512 display columns per line, and roughly 32 KiB of text. `x`, `y`, `padding`, `swatch_height`, `background`, and `text_color` are framebuffer/WASM layout fields and do not change TUI cell output.

## License

MIT

## Validation and cap semantics

- `is_canonical_color` requires exactly the `{r, g, b, a}` key set with whole-number `r`/`g`/`b` channels in `0..255` and finite alpha in `0..1`; alpha aliases, missing fields, fractional channels, and extra keys are rejected. `is_opaque`/`is_transparent` use the strict `parse_color_shape` contract and return `no` for malformed inputs.
- `sanitize_color` accepts forgiving complete finite numeric RGB/HSL values (clamping channels and wrapping hue) but rejects lists containing non-numeric/non-finite elements or malformed records as a whole, including unknown keys, mixed RGB/HSL keys, missing components, and non-finite/conflicting `a`/`alpha` opacity values.
- `sanitize_line` and `fit_cell_text` truncate raw text on grapheme boundaries (never splitting combining sequences or emoji clusters), strip complete and unterminated terminal escape sequences (`CSI`, `OSC`/`DCS`/`SOS`/`PM`/`APC`, generic `ESC`, and C1 introducers `U+0090`/`U+0098`/`U+009B`/`U+009D`-`U+009F`) before replacing remaining control characters (`Cc`, `U+2028`/`U+2029`) with ASCII spaces and removing format/bidi/zero-width characters (`Cf`, `U+202A`-`U+202E`, `U+2066`-`U+2069`, `U+200B`-`U+200F`, `U+FEFF`, etc.). Escape-sequence tails are never emitted as visible cell text.
- `fit_cell_text` pads to the requested display width and handles CJK/emoji double-width graphemes, combining marks, tabs/newlines, bidi/zero-width characters, and byte-cap cutoffs without splitting UTF-8 codepoints or graphemes.
- `hex_value` accepts at most 8 codepoints / 8 UTF-8 bytes before validation, rejecting oversized grapheme clusters deterministically. `try_parse_hex` rejects control, format, line-separator, and non-ASCII whitespace characters anywhere in the input (including trailing newlines/tabs) before trimming, while accepting ordinary ASCII-space padding.
- `lighten`, `darken`, `saturate`, and `desaturate` treat `amount` as a non-negative magnitude clamped to `[0, 1]`; negative and non-finite amounts clamp to `0` (no-op).
- `render_tui` suppresses cells/labels when `swatch_width` is `0`, matching `build_frame` framebuffer visibility rules.
- `palette_colors` scans at most 1024 input entries and caps emitted valid colors at 256, skipping invalid entries without consuming output slots. `blend_many` scans at most 1024 entries in source order, skips invalid entries (like `palette_colors`), and composites only valid colors; entries beyond the scan cap are ignored deterministically.
- Color record validation uses bounded exact-shape equality checks instead of enumerating `keys(record)`, so attacker-controlled records with oversized unknown-key sets are rejected in constant bounded comparisons without key-list allocation or iteration.
- `render_rbos_fb`/`render_wasm` target bindings are explicitly `[BLOCKED_BY_CORE]` (missing native framebuffer/WASM ABI primitives), documented in `docs/ledger/gui_color.md`, `docs/OUT_OF_SCOPE_FINDINGS_LEDGER.md`, and inline at the entry points.
