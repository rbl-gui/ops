# gui_wasm_bridge

Pure-Redblue deterministic bridge between canvas draw commands, TUI/rbos
framebuffer/WASM command streams, and browser/worker event streams (`gui-015`).

## Wire contracts

### Draw-command stream (`GW1`)

`encode_draw_commands(target, commands)` emits a canonical UTF-8 text stream:

```
GW1|<target>|<command-count>
push_clip|<x>|<y>|<width>|<height>
clear|<#rrggbb>
fill_rect|<x>|<y>|<width>|<height>|<#rrggbb>
stroke_rect|<x>|<y>|<width>|<height>|<#rrggbb>
line|<x1>|<y1>|<x2>|<y2>|<#rrggbb>
fill_circle|<cx>|<cy>|<radius>|<#rrggbb>
blit|<x>|<y>|<width>|<height>|<pixel-count>|<pixel0>,<pixel1>,...
text|<x>|<y>|<#rrggbb>|<utf8-hex>
```

- Targets are `wasm`, `rbos-fb`, and `tui`; unknown targets normalize to `wasm`.
- Every coordinate is finite, floored, and clamped to `[-1000000, 1000000]`.
- Colors normalize to lowercase `#rrggbb`; transparent/blank blit cells use `-`.
- Zero-size or negative rectangles, invalid colors, malformed records, and
  non-finite coordinates fail closed and emit no command.
- Command count, input scan count, coordinate size, pixel count, text byte
  length, and wire size are all bounded so adversarial input cannot trigger an
  unbounded loop or allocation.
- `text` payloads are UTF-8 hex encoded, so `|`, newlines, and multibyte
  characters survive transport byte-for-byte without delimiter confusion.
- `decode_draw_commands(wire)` validates the header, declaration count, field
  arity, UTF-8, and canonical shape; malformed input returns `ok: no`. CRLF
  line endings and trailing newlines are accepted; oversized fields and lines
  are rejected before splitting/allocating.
- `render_tui_frame(commands, width, height)` executes the command list on a
  bounded ASCII cell grid, honoring clips and TUI glyph cells. Rasterization is
  clip-bounded and charged against a global grid-write budget
  (`max_render_writes_value()`); degenerate strokes deduplicate edges and circle
  bounds are computed without rectangle sanitization truncation.
- Text/key payloads are validated as UTF-8 and reject NUL, ESC, DEL, disallowed
  C0 controls, and C1 controls, while allowing tab/LF/CR whitespace.

### Event stream (`GE1`)

`encode_event(event)` emits one canonical line. `encode_events(events)` wraps
lines with header `GE1|<count>`. `decode_events(payload)` accepts either a
header-framed stream or bare lines and returns:

```redblue
{ok: yes, events: [...], count: 1, skipped: 0, declared: 1, error: ""}
```

Supported canonical events:

- `pointer|<phase>|<id>|<x>|<y>|<button>|<buttons>|<mods>|<timestamp>`
- `key|<down|up>|<key-hex>|<code-hex>|<mods>|<repeat>|<timestamp>`
- `wheel|<x>|<y>|<delta-x>|<delta-y>|<mods>|<timestamp>`
- `resize|<width>|<height>`
- `focus|<0|1>|<timestamp>`
- `text|<utf8-hex>|<x>|<y>|<timestamp>`

Modifiers use canonical order `alt,ctrl,meta,shift` (or `-` for none).
`encode_events` caps output at `max_wire_bytes_value()` and emits a matching
declared count; writes/re-encodes stay within the same canonical wire budget.
Floating-point fields use a canonical shortest-decimal codec: decoding requires
an exact canonical token (`+1`, `01`, `1.000`, `-0`, `nan`, `inf`, and values
outside coordinate bounds are rejected) and preserves IEEE round-trip
precision including subnormals.
`decode_events` is fail-closed on non-text input, oversized payloads, malformed
headers, count mismatches, and excessive line/event counts. Individually
malformed event lines are skipped and counted in `skipped`; valid lines are
returned unchanged order. UTF-8 hex fields are strictly validated (overlong,
surrogate, truncated, and invalid continuation bytes are rejected). CRLF and
trailing newlines are accepted.

## Target support

- **TUI**: `encode_tui_draw_commands` and `render_tui_frame` (ASCII cell grid
  with clip stack, rectangles, lines, circles, blits, and first-column text).
- **rbos framebuffer**: `encode_rbos_draw_commands` emits the canonical
  `GW1|rbos-fb|...` stream consumed by the framebuffer command executor.
- **WASM**: `encode_wasm_draw_commands`, `encode_events`, `decode_events`
  (aliases `encode_wasm_event_stream`, `decode_wasm_event_stream`).

All operations are pure and immutable: input command lists, pixel lists, event
records, and modifier records are never mutated or aliased by returned values.

## Example

```redblue
import gui_wasm_bridge as gwb

let wire = gwb.encode_wasm_draw_commands([
  {op: "push_clip", x: 0, y: 0, width: 8, height: 4},
  {op: "fill_rect", x: 1, y: 1, width: 3, height: 2, color: "#ABC"},
  {op: "pop_clip"}
])

let frame = gwb.render_tui_frame([
  {op: "fill_rect", x: 1, y: 1, width: 3, height: 2, color: "#ffffff"}
], 6, 3)
# frame.text == "      \n ###  \n ###  "

let events = gwb.decode_events(gwb.encode_events([
  {type: "pointerdown", pointer_id: 1, x: 12, y: 8, button: 0, buttons: 1},
  {type: "keydown", key: "é", code: "KeyE", modifiers: {ctrl: yes}}
]))
```
