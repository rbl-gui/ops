# gui_vector_path

Pure-Redblue SVG path subset (`M`/`m`, `L`/`l`, `Q`/`q`, `C`/`c`, `Z`/`z`) parser,
adaptive Bézier flattening, and scanline rasterization for **Redblue** GUI targets:
headless/TUI, `rbos` framebuffer, and WASM command streams.

No native windowing, GPU, or runtime primitives are required. All exported
functions are pure with respect to their inputs: command lists and flattened
point lists are read-only and never mutated.

## API

### Parsing
- `parse_path(text)` -> `{ok, commands, error}` — canonical absolute commands:
  `{op: "M"|"L"|"Z", x, y}`, `{op: "Q", cx, cy, x, y}`,
  `{op: "C", c1x, c1y, c2x, c2y, x, y}`, `{op: "Z"}`.
  Handles relative forms, implicit repeated coordinate groups, compact number
  notation (`-`, `.`, `+`, `e`/`E`), commas/whitespace separators, and rejects
  malformed, non-finite, out-of-range, and oversized paths.

### Flattening
- `flatten_path(text, tolerance)` / `flatten(text, tolerance)` — parse + flatten.
- `flatten_commands(commands, tolerance)` — flatten canonical commands.
  Adaptive recursive subdivision of quadratic and cubic Béziers with flatness
  tolerance (sanitized to `[0.001, 10000]`, default `0.25`), bounded depth, and
  bounded point/subpath counts. Returns `{ok, subpaths, error, truncated}`.

### Bounds
- `subpath_bounds(points)` / `path_bounds(subpaths)` -> `{ok, min_x, min_y, max_x, max_y, error}`.

### Scanline Fill
- `scanline_spans(subpaths, width, height)` / `scanline_fill(...)` — nonzero winding rule.
- `scanline_spans_result(...)` / `scanline_spans_evenodd_result(...)` — structured `{ok, spans, error}` variants that propagate malformed-geometry, crossing, span, and work-budget errors.
- `scanline_spans_evenodd(subpaths, width, height)` — even-odd rule.
- `scanline_spans_rule(subpaths, width, height, rule)` — select rule (`"evenodd"` otherwise nonzero).
- `fill_path(text, tolerance, width, height)` / `fill_commands(...)` / `rasterize_path(...)`.

Spans are `{y, x0, x1}` with integer pixel coordinates (`x0 <= x1`, clipped to
`[0, width)`), sampled at pixel centers `y + 0.5`.

### Output Adapters
- `spans_to_mask(spans, width, height)` — dense 0/1 row matrix (bounded pixel budget).
- `render_ascii(spans, width, height)` / `render_ascii_chars(spans, width, height, on_char, off_char)` / `render_tui(text, tolerance, width, height)` — TUI text lines.
- `framebuffer_rects(spans)` — `{x, y, width, height: 1}` rects for `rbos` framebuffer.
- `command_stream(spans)` / `wasm_command_stream(spans)` — `{op: "fill_span", y, x0, x1}` WASM commands.
- Checked structured variants `spans_to_mask_checked`, `render_ascii_checked`, `render_ascii_chars_checked`, `framebuffer_rects_checked`, and `command_stream_checked` return `{ok, ..., error}` for invalid records or budget violations. `render_tui` propagates these errors directly.

## Safety & Limits

Bounded input size, command count, coordinate magnitude (including post-relative
addition), flattening depth and point count, raster dimensions, per-row and
cumulative crossing counts, span counts, edge-test and crossing work budgets,
adapter span count, render/mask pixel count, and render character length prevent
unbounded loops and memory blowups. Parsing follows strict SVG comma-wsp grammar:
commas are allowed only between numeric arguments. Direct geometry, crossing,
and span records are validated and finite; intersection abscissae are clamped to
the finite coordinate domain. `nothing`, empty, nil-entry, zero/negative
dimension, and degenerate geometry inputs are handled explicitly.

## Tests

```sh
rb test src/gui_vector_path.rbl
rb test tests/gui_vector_path_test.rbl
```
