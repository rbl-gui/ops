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
  `sanitize_canvas` validates every entry individually before any join or
  hash (never trusting a joined buffer to establish canonicality), rejects
  commas, CR/LF, non-text entries, and colors longer than
  `max_color_length_value()`, and normalizes malformed/invalid entries to `""`.
  Canvases returned by the module carry an internal `_cap` keyed
  HMAC-SHA256 (RFC 2104, 64 hex chars) over dimensions, exact pixel count,
  clip metadata, and an authenticated pixel-tree root (`_digest`). Pixels are
  bound through a secret-keyed SHA-256 Merkle tree over fixed 256-pixel chunks
  (`_tree`); each leaf is domain-separated with its chunk index/count and the
  internal tree salt, and the capability authenticates the tree root. Writes
  update only affected leaf chunks and ancestor hashes instead of re-hashing
  every chunk, so repeated edits on a maximum-size canvas are not quadratic.
  Canvases also carry a pixel commitment (`_pix`) guarded by `_pixmac`.
  Bounded canvases (`<= 4096` pixels) hash the complete canonical pixel list
  together with every Merkle-tree level; canonical pixel data and tree levels
  are joined with unambiguous delimiters so delimiter- or newline-containing
  legacy inputs cannot collide, and every pixel entry is canonical-validated
  before any join allocation. Large canvases use an O(1) commitment over the
  exact pixel count and authenticated Merkle root for normal reading, while
  every edit or clip operation authenticates all pixel chunks and every Merkle
  leaf/internal node in bounded blocks before re-signing. `_pixmac` binds `_pix`
  to the canvas width, height, tree root/digest, full capability, key id, and
  a domain-separated version tag (`gui_canvas2d.pixmac.v2`). Splicing `_pix`,
  `_pixmac`, or pixels from another canvas fails even when dimensions, pixels,
  or clip match; legacy clones without those fields fall back to leaf-by-leaf
  verification. Overlapping row spans are clipped, sorted, and merged into
  disjoint intervals before painting and before digest updates, so every
  painted pixel contributes exactly once. Normal read/edit paths retain no
  global pixel payload or tree-value caches: a bounded metadata-verification
  cache stores already-authenticated metadata snapshots keyed by key
  generation, exact canvas content, and an O(1) tree trust token (no deep
  level-array comparisons on reads), invalidates on key changes, and never
  caches raw pixels; internally constructed immutable trees are recorded in a
  bounded trust registry bound to active `{kid, salt, pixel_count, root,
  token}` with an immutable snapshot and cleared when the active key changes. Merkle
  tree nodes are validated individually (type, exact 64-char width, canonical
  lowercase hex) with no join over untrusted entries, and trusted reads use
  the registered snapshot rather than caller-supplied levels. Reads verify
  only the accessed chunk (and salted Merkle path for unregistered trees),
  while every edit and
  metadata-only clip operation, together with explicit full-validation
  boundaries (`sanitize_canvas`, authenticated serialization, render/TUI,
  re-keying), recomputes every chunk leaf and every internal node before
  signing so tampered untouched chunks or off-path tree nodes are never
  re-signed as trusted output data.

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
  rejected closed. Records without authentication markers are rejected closed
  across every canvas-input API (`sanitize_canvas`, reads, edits, rendering,
  and serialization). Plain untrusted payloads must be imported explicitly with
  `import_canvas_untrusted`, which canonicalizes public fields into an unsigned
  record and never issues `_cap`, `_digest`, or `_tree`; `deserialize_canvas`
  is the explicit serialized-payload boundary that rebuilds and re-signs
  canonical public fields under the active key. Read-only public snapshots deep-copy pixel lists, tree levels, and clip
  metadata, while geometry-only reads (`canvas_bounds`, `canvas_clip`,
  `pixel_index`, `in_bounds`, `in_clip`) copy only metadata and never expose
  mutable aliases; `get_pixel` validates against the source tree without
  retaining an alias. Read-only
  metadata queries verify dimensions/clip/capability; `get_pixel` additionally
  verifies the accessed chunk's leaf (and salted ancestor path, with
  constant-time stored-node comparisons, unless the tree is an immutable
  internally constructed tree registered as structurally trusted) before
  returning canonicalized data, so an altered chunk cannot be read through a
  stale capability while an untouched sibling chunk remains independently
  verifiable. All mutating and clip operations, including bounded canvases and
  legacy clones without `_pix`, fully authenticate every canonical chunk and
  internal tree node before re-signing and fail closed to an empty canvas when
  any off-path node or chunk is inconsistent. `sanitize_canvas` remains the
  explicit full-validation boundary and fails closed to an empty canvas for
  inconsistent authenticated records.

### Capability keys and persistence boundary

- The Redblue runtime in this track does not expose a runtime-attested OS
  CSPRNG primitive (tracked as `[BLOCKED_BY_CORE]` in
  `docs/ledger/gui_canvas2d.md`), so the module fails closed at load: no
  default capability key is installed, `csprng_available()` is `no`,
  `csprng_attested_available()` is `no`, `reset_capability_key()` returns
  `no`, and `set_capability_key()` returns `no` until an explicit entropy
  provider is installed. No UUID shape, uniqueness, or statistical probe is
  treated as cryptographic attestation.
- Call `configure_entropy_source(provider)` with a trusted zero-argument
  provider returning non-empty text or a non-empty list of 0..255 integers.
  Injected providers are treated as **fully trusted caller-supplied material**
  and are never reported as cryptographically attested or security-validated:
  predictable/cyclic or cross-call replayed providers are accepted, and the
  caller is responsible for OS CSPRNG quality. The provider is invoked for
  fresh entropy on every key/key-id draw (domain-separated through SHA-256
  into the capability key and key-id salts) and establishes the default
  process key. Both this entry point and `configure_entropy_source_strict(provider)`
  run best-effort hygiene probes over full draw outputs before installing
  (4 draws for the compatibility entry point, 16 for the strict entry point)
  that reject accidental empty/truncated outputs, single-install stuck or
  immediately replayed values, low-diversity outputs (each draw at least six
  distinct bytes and the batch at least twelve), and provider exceptions.
  These checks are fault hygiene, not cryptographic validation. Failed or
  throwing installs never leave a half-installed provider and purge cached
  HMAC pads; they restore the previously installed provider/injected flag and
  active key state.
  `entropy_provider_available()` reports whether a caller provider is
  configured, while `csprng_available()` and `csprng_attested_available()`
  always return `no` until core exposes an attested entropy primitive.
  `csprng_status()` reports `ok: no`, `source: "injected"`,
  `attested_os_csprng: no`, `provider_attested: no`, `provider_installed: yes`,
  `trust: "caller-supplied-unattested"`, and `reason:
  "injected-entropy-source"`; `key_state_status()` exposes `csprng_ok`,
  `csprng_attested`, `csprng_provider_installed`, `csprng_reason`,
  `capability_ready`, and `trusted_count`.
- Call `set_capability_key(key)` (or alias `configure_capability_key(key)`)
  before creating or restoring canvases to configure an explicit shared
  secret (after installing an entropy provider for fresh key-id salts). `key` must be text or a list of 0..255 byte values encoding at least
  32 bytes (256 bits) and at most 1024 bytes; short keys such as `"a"` or
  `[1]`, malformed octets, oversized inputs, low-diversity keys (fewer than
  twelve distinct byte values or any single byte dominating the key), and
  periodic or near-periodic repeated keys are rejected.
  Text and byte-list keys are stored in distinct `txt:`/`bytes:` domains so
  `"hex:010203"` and `[1, 2, 3]` never collide. Invalid keys return `no` and
  leave the active key unchanged. Reusing the same key deterministically
  reproduces capabilities and digests for identical pixel/clip state.
- Exposed key ids (`kid`) are domain-separated with a fresh injected-entropy
  salt per installed key state rather than an unsalted deterministic hash of the key
  material, so `key_state_status()` does not provide an offline-verifiable
  oracle for guessing weak configured secrets. Canvas keyring administration
  (`pin_canvas_key`/`unpin_canvas_key`) first verifies the canvas metadata and
  full pixel/tree binding before changing pin state; canvas-provided `_kid`
  text alone is never trusted. If every retained state is pinned at the
  keyring capacity, installing or resetting a key fails closed instead of
  evicting a live state.
- Per-session/per-tenant isolation is available through
  `create_capability_context()`, `with_capability_context(context, action)`,
  `revoke_key_state(kid)`,
  `capability_context_set_key(context, key)`,
  `capability_context_reset_key(context)`, and
  `capability_context_status(context)`. Each context snapshots and restores
  its own keyring, trust registry, verification cache, and work counters, so
  global key rotation never mutates another context's state. Context execution
  runs in a `try/catch/finally` boundary: nested/reentrant context execution and
  context creation while busy fail closed, abnormal action exits discard
  partial tenant mutations and return `nothing`, and the global default slot is
  always restored. Context ids are validated as canonical lowercase 64-char hex
  and compared in constant time. The context registry is capped at 64 entries
  and fails closed on overflow without evicting the oldest tenant. Isolated
  contexts start without entropy-administration permission; only the default
  owner context may grant permission to a tenant id, and even a granted tenant
  cannot replace the process-global entropy provider used by other contexts.
  `destroy_capability_context(ctx)` (aliases `revoke_capability_context` /
  `expire_capability_context`) removes a tenant entry and drops its keyring,
  trust registry, and verification-cache references immediately, freeing the
  registry slot; `capability_context_count()` and
  `max_capability_contexts_value()` expose registry occupancy/limit. Logical
  eviction does not physically wipe immutable bytes in this runtime; see
  `docs/ledger/gui_canvas2d.md` (`gui_canvas2d-memory-zeroization`).
- The process keeps a bounded keyring of recent key states (latest 64). When
  the active key changes, a canvas authenticated by a retained previous key is
  not silently blanked: `sanitize_canvas`, `get_pixel`, mutating operations,
  and `serialize_canvas` perform a controlled re-key under the active key while
  preserving the exact pixels and clip, or callers can use
  `rekey_canvas(canvas)` explicitly. A canvas whose authentication cannot be
  verified under any retained key (for example a forged capability or a stale
  cap from an unrelated process/keyring) fails closed and is sanitized to an
  empty canvas. Callers can explicitly revoke compromised/retired key ids with
  `revoke_key_state(kid)`: revocation removes the state and any matching pin,
  clears active capability state if the active kid was revoked, bumps key
  generation, clears trust/verification caches, and is recorded in
  `key_state_status().revoked_count`/`revoked_kids`. Revoked kids are rejected
  by canvas verification, `get_pixel`, edits, re-keying, pin management,
  authenticated serialization, and authenticated envelope deserialization
  (including historical-key envelopes), even if a keyring entry otherwise
  survives. Revocation is scoped to the active context, and non-revoked
  historical keys retain the controlled re-key behavior above.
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
  `sanitize_rect` remains the bounded rendering normalizer (`+/-1e6` clamps),
  while `make_rect`, `rect_is_empty`, `rect_contains`, `rect_contains_point`,
  `rect_intersects`, and `intersect_rects` preserve raw finite geometry before
  testing/intersecting (e.g. `{x: -2000000, width: 5000000}` spans pixel `0`).
- Secret validation/lookups avoid early-exit comparisons and scan the bounded
  keyring with fixed-width digest comparisons; configured-key periodicity
  checks use O(n) forward/reverse Z arrays across all periods and have no
  value-dependent early exit; failed key installs and entropy reconfigurations
  purge cached key-equivalent HMAC pads. Constant-work comparison primitives
  are best-effort fixed-width implementations: the hex64 path avoids regex and
  variable-length hashing, while `constant_time_text_equal_status` reports
  contract class (`ok`/`mismatch`/`invalid_type`/`oversized`) by design. The
  runtime has no timing-attested compare primitive, and
  `constant_time_rounds` is deterministic instrumentation rather than measured
  timing (see ledger `gui_canvas2d-constant-time`).
- Negative or zero dimensions are empty and never draw.
- Dimensions are capped at `4096`; canvases whose area would exceed
  `1,000,000` pixels are rejected as `0 x 0` to keep loops and allocations
  bounded.
- Clip-stack depth is capped at `64`; deeper raw stacks are truncated by
  `sanitize_canvas`, authenticated canvases carrying an oversized stack fail
  closed, and `push_clip` fails closed at the cap by rejecting the overflow
  push without mutating the active clip or LIFO stack so a later `pop_clip`
  restores the exact previous frame.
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
  `reset_capability_key()`, `configure_entropy_source(provider)`,
  `configure_entropy_source_strict(provider)`,
  `entropy_provider_available()`, `create_capability_context()`, `with_capability_context(context, action)`,
  `capability_context_set_key(context, key)`,
  `capability_context_reset_key(context)`,
  `capability_context_status(context)`, `csprng_status()`,
  `csprng_available()`, `key_state_status()`, `rekey_canvas(canvas)`,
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
- `render_frame(target, canvas, layout)` is the shared builder; unknown,
  malformed, or control-character targets sanitize to the neutral `"custom"`
  target so they can never reach a platform sink.
- Every frame also includes a versioned deterministic `stream`
  (`gui_canvas2d.commandstream.v1`), `format` (`gui_canvas2d.frame.v1`), and
  an explicit `abi` record documenting pixel format, fail-closed error contract,
  `host_present: no`, and the target's `[BLOCKED_BY_CORE]` ledger reference.
  Native rbos framebuffer present/blit and WASM host canvas bindings remain
  blocked upstream (`gui_canvas2d-rbos-fb-output`, `gui_canvas2d-wasm-output`);
  these adapters emit serialized command data only.

Each non-empty frame contains commands:

1. `{op: "push_clip", x, y, width, height}`
2. optional `{op: "fill_rect", ..., color}` when a background color is given
3. `{op: "blit", x, y, width, height, pixels}` carrying the rasterized pixels
4. `{op: "pop_clip"}`

Zero-size frames return an empty command list.
