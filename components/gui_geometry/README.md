# gui_geometry

Pure-Redblue 2D geometry toolkit (`gui-001`) covering points and sizes, axis-aligned `Rect` math, CSS-style `EdgeInsets`, 2D affine transforms, hit-boxes, and deterministic TUI / `rbos` framebuffer / WASM render adapters.

## Modules and targets
- **Core geometry**: finite-number guards, rect/inset/point/transform sanitizers with bounded ranges, overflow-safe clamping, and immutable inputs.
- **Points and vectors**: `make_point`, `sanitize_point`, add/sub/scale/dot/cross, distance, Manhattan distance, lerp, point-in-rect clamping, and point-cloud bounds.
- **Rects**: half-open `[x, x+width) x [y, y+height)` containment, intersection, clipping, union, intersection area, inset/outset, offset, resize, and equality. Negative or non-finite sizes normalize to empty rects.
- **EdgeInsets**: numbers, CSS 1/2/3/4-value lists, or records with `top/right/bottom/left` (plus `t/r/b/l`, `vertical/horizontal`, `x/y`, `all` aliases). Negative values are allowed for outsets.
- **Transforms**: 2D affine matrix `{a, b, c, d, e, f}` with `x' = a*x + c*y + e`, `y' = b*x + d*y + f`; compose, invert with singular-matrix and inverse-overflow guards, translate, scale, modulo-normalized rotation, apply to points, and axis-aligned bounding-box mapping for rects.
- **Hit-boxes**: rect + optional transform + optional world-space clip + enabled/visible/z metadata; exact inverse-transform point testing guarded by world bounds, local/world conversion, detailed hit reports, and z-ordered topmost hit testing with bounded traversal.
- **Targets**:
  - `tui`: bounded line summaries (`render_tui`, `tui_rect_line`, `tui_hit_line`) with grapheme-safe UTF-8 text; rect tokens and hit coordinates use the same derived coordinate domain as scene bounds and frame adapters.
  - `rbos-fb`: framebuffer command stream (`render_rbos_fb`, `fb_frame`) using `fill_rect` and `draw_text` with frame background, border, padding, and clip.
  - `wasm`: compact command stream (`render_wasm`, `wasm_frame`, `wasm_commands`) using `begin`, `rect`, and `end` operations. Both `rbos-fb` and `wasm` use the shared `layout_viewport` / `visible_entry_rect` offset, padding, and inner-frame clip policy so off-frame rects are clipped or skipped identically.

## Usage
```redblue
import gui_geometry as gg

let panel = gg.make_rect(10, 20, 120, 80)
let padded = gg.inset_rect_edges(panel, gg.insets_xy(4, 2))
let rotated = gg.transform_rotate_deg(90)
let box = gg.make_hitbox(panel, {id: "panel", transform: rotated, clip: gg.make_rect(0, 0, 320, 200)})
let hit = gg.hit_test_hitboxes([box], 5, 30)
# hit.found == yes, hit.id == "panel"

let tui = gg.render_tui([panel, box], {max_lines: 8})
let fb = gg.render_rbos_fb([panel], {width: 160, height: 100})
let wasm = gg.render_wasm([panel], {width: 160, height: 100})
```

## Normalization rules
- Input coordinates clamp to `[-1000000, 1000000]`; extents and dimensions clamp to `[0, 1000000]`; frame dimensions clamp to `[0, 4096]`. Derived render coordinates (layout offset + padding + scene rect) use the wider compositional domain `[-max_derived_coord(), max_derived_coord()]` (`±4000000`) so shifting and clipping never re-clamps already-derived geometry.
- Non-finite numbers (`NaN`, infinities), missing fields, and malformed records/lists fall back to documented defaults. `sanitize_float` and `sanitize_whole` validate caller-supplied bounds (invalid, reversed, or fractional bounds are normalized; fallbacks are clamped) and `sanitize_whole` always returns a whole number within the requested bounds.
- Geometry uses half-open rects: `rect_contains` excludes the right and bottom edges and rejects empty rects. `point_clamp_rect` uses the same `max_derived_coord()` rect/point domain as `rect_contains` and returns the sanitized rect origin directly for malformed probes, so `rect_contains(r, p.x, p.y)` holds for every probe `p` and non-empty rect `r`.
- Transforms use a relative singularity epsilon and reject inverses whose components exceed `max_transform_component()`; rotation angles are reduced modulo 2π / 360° rather than clamped. Singular transforms are never reported as active hit-boxes.
- All list/scene/hit-test traversals share the `max_scene_items()` cap (1024). `*_info` helpers and render frames expose `truncated`, `processed`, and `total` so dropped inputs are visible; state inputs are never mutated.
- Text sanitization removes ANSI CSI/OSC/DCS sequences (including unterminated escape tails), C0/C1 controls, Unicode format/bidi overrides (BMP and supplementary-plane Kaithi, tag, shorthand, musical, and hieroglyph format controls), and line/paragraph separators, and bounds line/label/color output (`max_text_length`, `max_label_length`, `max_color_length`). TUI text helpers operate on grapheme clusters, never byte offsets or raw byte slicing, and each rendered line is capped to the layout width.
