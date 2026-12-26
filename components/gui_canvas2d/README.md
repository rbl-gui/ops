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

- Pixels are canonical `#rrggbb` strings; `""` means transparent.
  `sanitize_canvas` validates entries individually (never by joining the
  buffer), rejects commas, CR/LF, non-text entries, and colors longer than
  `max_color_length_value()`, and normalizes malformed/invalid entries to `""`.
  Canvases returned by the module carry an internal `_cap` keyed
  HMAC-SHA256 (RFC 2104, 64 hex chars) over dimensions, exact pixel count,
  clip metadata, and an authenticated pixel-tree root (`_digest`). Pixels are
  bound through a secret-keyed SHA-256 Merkle tree over fixed 256-pixel chunks
  (`_tree`); each leaf is domain-separated with its chunk index/count and the
  internal tree salt, and the capability authenticates the tree root. Writes
  update only affected leaf chunks and ancestor hashes instead of re-hashing
  every chunk, so repeated edits on a maximum-size canvas are not quadratic.
  Canvases also carry a full pixel-and-tree commitment (`_pix`) guarded by
  `_pixmac`. Canonical pixel data and Merkle-tree levels are joined with
  unambiguous delimiters so delimiter- or newline-containing legacy inputs
  cannot collide. `_pix` hashes the complete canonical pixel list together
  with every Merkle-tree level for all canvas sizes. `_pixmac` binds that
  digest to the canvas width, height, tree root/digest, full capability, key
  id, and a domain-separated version tag (`gui_canvas2d.pixmac.v2`). Splicing
  `_pix`, `_pixmac`, or pixels from another canvas therefore fails even when
  the dimensions, pixels, or clip match; legacy clones without those fields
  fall back to leaf-by-leaf verification. Overlapping row spans are clipped,
  sorted, and merged into disjoint intervals before painting and before digest
  updates, so every painted pixel contributes exactly once. Normal read/edit
  paths are stateless and do not retain global pixel/tree caches; reads verify
  the accessed chunk's Merkle path, while every edit/re-key validates the full
  pixel-and-tree commitment before re-signing so touched or untouched chunk
  tampering fails closed.

  `sanitize_canvas` is the explicit full-validation boundary: it revalidates
  dimensions, pixel-list length, clip bounds, stack depth, the capability, the
  `_pix`/`_pixmac` identity binding, the exact tree depth, every leaf, and
  every internal node hash against the authenticated tree before accepting a
  canvas. Any record carrying authentication markers (`_cap`, `_digest`,
  `_tree`, `_pix`, `_pixmac`, or `_kid`) that fails verification fails closed
  to `empty_canvas()` (`0 x 0`, empty pixels) instead of allocating blank
  attacker-sized pixels or minting fresh capabilities. Cached-digest pixel
  substitution, forged public markers, altered clips, spliced/replayed
  capabilities, and cross-canvas pixel/MAC splice attempts are therefore
  rejected closed. Untrusted raw records without authentication markers are
  canonicalized and sanitized under the active key. Read-only
  metadata queries verify dimensions/clip/capability; `get_pixel` additionally
  verifies the accessed chunk's leaf and salted ancestor path (including
  constant-time stored-node comparisons) before returning canonicalized data,
  so an altered chunk cannot be read through a stale capability while an
  untouched sibling chunk remains independently verifiable. Mutating
  operations verify the touched chunks and their paths before re-signing.
  Every edit and re-key path validates the complete pixel-and-tree commitment
  (including legacy clones recomputing every salted internal node) before any
  fresh capability is issued, so tampering in a touched chunk, an untouched
  chunk, or an off-path node fails closed and is never re-signed.
  `sanitize_canvas` remains the explicit full-validation boundary and fails
  closed to an empty canvas for inconsistent authenticated records.

### Capability keys and persistence boundary

- The default capability/tree key is a fresh 256-bit per-process secret
  produced by an explicit CSPRNG wrapper: four independent OS `getrandom(2)`
  backed UUIDv4 draws are domain-separated and mixed through SHA-256. Canvases
  with capabilities are therefore process-local by default.
  `reset_capability_key()` draws a fresh secret with the same CSPRNG.
- Call `set_capability_key(key)` (or alias `configure_capability_key(key)`)
  before creating or restoring canvases to configure an explicit shared
  secret. `key` must be text or a list of 0..255 byte values encoding at least
  32 bytes (256 bits) and at most 1024 bytes; short keys such as `"a"` or
  `[1]`, malformed octets, oversized inputs, low-diversity keys (fewer than
  eight distinct byte values), and short-period repeated keys are rejected.
  Text and byte-list keys are stored in distinct `txt:`/`bytes:` domains so
  `"hex:010203"` and `[1, 2, 3]` never collide. Invalid keys return `no` and
  leave the active key unchanged. Reusing the same key deterministically
  reproduces capabilities and digests for identical pixel/clip state.
- Exposed key ids (`kid`) are domain-separated with a fresh OS-CSPRNG salt per
  installed key state rather than an unsalted deterministic hash of the key
  material, so `key_state_status()` does not provide an offline-verifiable
  oracle for guessing weak configured secrets. Canvas keyring administration
  (`pin_canvas_key`/`unpin_canvas_key`) first verifies the canvas metadata and
  full pixel/tree binding before changing pin state; canvas-provided `_kid`
  text alone is never trusted. If every retained state is pinned at the
  keyring capacity, installing or resetting a key fails closed instead of
  evicting a live state.
- The process keeps a bounded keyring of recent key states (latest 64). When
  the active key changes, a canvas authenticated by a retained previous key is
  not silently blanked: `sanitize_canvas`, `get_pixel`, mutating operations,
  and `serialize_canvas` perform a controlled re-key under the active key while
  preserving the exact pixels and clip, or callers can use
  `rekey_canvas(canvas)` explicitly. A canvas whose authentication cannot be
  verified under any retained key (for example a forged capability or a stale
  cap from an unrelated process/keyring) fails closed and is sanitized to an
  empty canvas.
- `serialize_canvas(canvas)` returns only canonical public data
  (`width`, `height`, `pixels`, `clip`, `clip_stack`) and never emits `_cap`,
  `_digest`, `_pix`, `_pixmac`, `_tree`, or `_kid`. `deserialize_canvas(record)`
  is the untrusted trust boundary: it discards any supplied authentication
  fields, canonicalizes dimensions/pixels/clips, and re-keys the canvas under
  the current capability key. That bare payload is unauthenticated data;
  callers that require transport integrity use the authenticated envelope
  boundary `serialize_canvas_authenticated(canvas)` /
  `deserialize_canvas_authenticated(envelope)`, which signs the exact canonical
  payload with the capability key (`version: "gui_canvas2d.auth.v1"`, key id,
  and HMAC-SHA256 MAC) and fails closed to an empty canvas on payload, clip,
  version, key-id, or MAC tampering. Large envelopes (`> 65536` pixels) sign a
  compact manifest binding dimensions, clip metadata, canonical pixel digest,
  and the full salted Merkle-tree commitment; deserialization verifies the MAC
  and then rechecks every leaf/internal node against the exact payload pixels
  before returning or re-keying a historical-key canvas, never raw
  deserializing attacker pixels. For cross-process transfer, configure the
  same shared key on both sides so authenticated envelopes verify and reproduce
  the original capability; alternatively accept re-keying under the receiver's
  key via bare deserialization.
  `capability_hmac(key, message)` normalizes both text and raw byte-list inputs
  to one canonical byte-list representation, including keys longer than the
  64-byte SHA-256 HMAC block size, rejects empty keys with `""` (fail closed),
  and compares secrets in constant time.
- `#rgb` shorthand is expanded and uppercase hex is normalized to lowercase.
- The actual `nothing` value, `""`, `"transparent"`, `"none"`, and `"nothing"`
  (matched case-insensitively after trimming) are transparent/erasing colors.
- Invalid colors are ignored for draw calls (no-op), while transparent colors
  erase pixels when painted.
- Color-string preprocessing is capped at `64` bytes; a pre-conversion
  codepoint-length guard keeps `bytes.from_text` allocations bounded even for
  a single adversarial combining/ZWJ grapheme containing multi-megabyte text.
- Coordinates are sanitized and floored. `clamp_whole` validates finite,
  ordered bounds and clamps only after flooring; invalid fallback arguments
  are normalized and bounded so they cannot escape the sanitizer contract.
- Rectangles are half-open: `[x, x + width) x [y, y + height)`.
- Negative or zero dimensions are empty and never draw.
- Dimensions are capped at `4096`; canvases whose area would exceed
  `1,000,000` pixels are rejected as `0 x 0` to keep loops and allocations
  bounded.
- Clip-stack depth is capped at `64`; deeper stacks are truncated by
  `sanitize_canvas`, and `push_clip` fails closed at the cap by intersecting
  the active clip with the requested rectangle even when it cannot push.
- Line rasterization uses overflow-safe clipping (anchored at the endpoint or
  midpoint nearest the clip rect, then evaluated in intercept form so extreme
  asymmetric endpoints do not overflow or lose rect coordinates) plus Bresenham
  with a bounded step guard and batched pixel writes, so offscreen or extreme
  finite coordinates up to `+-1e308` cannot loop forever, lose geometry, or
  rewrite the pixel buffer per step.
- `clear` on a zero-area canvas preserves the canvas dimensions and resets the
  clip to the matching full bounds instead of collapsing to `0 x 0`.
- Raster operations build fresh pixel lists and never mutate their input
  canvases or alias their pixel buffers.

## API

### Construction and helpers

- `new_canvas(width, height)`, `new_canvas_filled(width, height, color)`
- `sanitize_canvas(canvas)`, `canvas_bounds(canvas)`, `canvas_clip(canvas)`
- `set_capability_key(key)` / `configure_capability_key(key)`,
  `reset_capability_key()`, `rekey_canvas(canvas)`,
  `serialize_canvas(canvas)`, `deserialize_canvas(record)`,
  `serialize_canvas_authenticated(canvas)`,
  `deserialize_canvas_authenticated(envelope)`,
  `capability_hmac(key, message)` (malformed or oversized keys/messages return
  `""`), `constant_time_text_equal(left, right)`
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
- Radius is clamped to `0 .. floor(min(width, height) / 2)`; all arguments
  must be finite numbers, and geometry/radius are sanitized before distance
  arithmetic.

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
- Empty canvases render as `""`; glyphs are accepted only as a single
  single-column BMP codepoint (at most 3 UTF-8 bytes) so multibyte UTF-8 is
  never byte-sliced. Multi-codepoint clusters, zero-width/combining marks,
  wide/fullwidth East Asian glyphs, emoji, and control characters (C0/C1, DEL,
  newlines, tabs, ANSI ESC sequences, bidi formatting controls) are rejected as
  custom glyphs and replaced by the safe `"#"` / `" "` defaults. Oversized
  glyph strings are rejected before grapheme/codepoint scanning.

### rbos framebuffer and WASM command streams

- `sanitize_layout(layout, canvas)` normalizes `{x, y, width, height, background}`;
  width/height are capped at `4096`, and layouts whose frame area exceeds
  `1,000,000` pixels collapse to a zero-size frame with no draw commands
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
