# gui_wasm_bridge

Deterministic WASM canvas draw-command encoder/decoder and GUI event
encoder/decoder, written in pure Redblue.

The component is target-aware for `tui`, `rbos-fb` (framebuffer), and `wasm`
backends. Streams carry a validated target byte so the same deterministic
command/event model can be routed to any of the three targets.

## Binary protocol

All integers are little-endian. Text is UTF-8 prefixed with its **byte** length,
never its character count. Streams are capped at 4 MiB, 10,000 frames, and
1 MiB per text field.

### Stream header (12 bytes)

| Offset | Size | Field |
|---|---|---|
| 0 | 4 | Magic: `RBW1` for draw streams, `RBE1` for event streams |
| 4 | 1 | Protocol version (`1`) |
| 5 | 1 | Target id: `1` = `tui`, `2` = `rbos-fb`, `3` = `wasm` |
| 6 | 1 | Flags (must be `0`) |
| 7 | 1 | Reserved (must be `0`) |
| 8 | 4 | Frame count (u32 LE) |

Each frame is `[opcode: u8][payload_len: u32 LE][payload bytes]`.

### Draw commands

| Opcode | Type | Payload |
|---|---|---|
| 1 | `clear` | `color` u32 (`0xRRGGBBAA`) |
| 2 | `fill_rect` | `x` i32, `y` i32, `width` u32, `height` u32, `color` u32 |
| 3 | `stroke_rect` | same as `fill_rect` plus `line_width` u32 |
| 4 | `draw_line` | `x1`, `y1`, `x2`, `y2` i32, `color` u32, `line_width` u32 |
| 5 | `draw_text` | `x`, `y` i32, `color` u32, `font_size` u32, `text_len` u32, UTF-8 bytes |
| 6 | `set_clip` | `x`, `y` i32, `width`, `height` u32 |
| 7 | `clear_clip` | empty |
| 8 | `draw_circle` | `cx`, `cy` i32, `radius` u32, `color` u32, `filled` u8 (`0`/`1`) |
| 9 | `present` | empty |

Zero-width/zero-height rects, zero-radius circles, and negative coordinates are
valid. Negative dimensions, fractional/out-of-range numbers, empty text, and
invalid booleans are rejected with catchable runtime errors. Line width is
`1..1024`; font size is `1..4096`.

### Events

| Opcode | Type | Payload |
|---|---|---|
| 1/2/3 | `pointer_down` / `pointer_move` / `pointer_up` | `x`, `y` i32, `button` u8, `modifiers` u8, `pointer_id` u32 |
| 4/5 | `pointer_cancel` / `pointer_leave` | `pointer_id` u32 |
| 6 | `wheel` | `x`, `y`, `delta_x`, `delta_y` i32, `modifiers` u8 |
| 7 | `key_down` | `key_code` u32, `modifiers` u8, `repeated` u8 (`0`/`1`) |
| 8 | `key_up` | `key_code` u32, `modifiers` u8 |
| 9 | `text_input` | `text_len` u32, UTF-8 bytes |
| 10 | `resize` | `width`, `height` u32 |
| 11 | `focus` | `focused` u8 (`0`/`1`) |
| 12/13 | `blur` / `close` | empty |

Decoded `key_down` records use the field name `repeated` (Redblue reserves
`repeat` as a keyword).

## API

```redblue
import gui_wasm_bridge as b

// Pack RGBA bytes into 0xRRGGBBAA.
set red to b.rgba(255, 0, 0, 255)

// Construct validated commands.
set commands to [
    b.set_clip(0, 0, 320, 240),
    b.clear(b.rgba(0, 0, 0, 255)),
    b.fill_rect(10, 10, 100, 40, red),
    b.stroke_rect(10, 10, 100, 40, 4294967295, 2),
    b.draw_line(10, 60, 110, 60, red, 1),
    b.draw_text(16, 20, "Hello, 世界", 4294967295, 16),
    b.draw_circle(160, 120, 20, red, yes),
    b.clear_clip(),
    b.present()
]

set stream to b.encode_draw_commands(commands)             // target = wasm
set fb_stream to b.encode_draw_commands_for("rbos-fb", commands)
set decoded to b.decode_draw_commands(stream)

// Events
set events to [
    {type: "pointer_down", x: 4, y: 8, button: 0, modifiers: 0, pointer_id: 1},
    {type: "key_down", key_code: 65, modifiers: 2, repeated: no},
    {type: "text_input", text: "hé"},
    {type: "resize", width: 800, height: 600},
    {type: "close"}
]
set wire to b.encode_events_for("wasm", events)
set inbox to b.decode_events(wire)
set first_event to b.decode_event(b.encode_events([events[0]]))
```

Public functions:

- Constructors: `rgba`, `clear`, `fill_rect`, `stroke_rect`, `draw_line`,
  `draw_text`, `set_clip`, `clear_clip`, `draw_circle`, `present`
- Targets: `supports_target`, `target_id`, `target_name`
- Draw codec: `encode_draw_commands`, `encode_draw_commands_for`,
  `decode_draw_commands`
- Event codec: `encode_events`, `encode_events_for`, `decode_events`,
  `decode_event`

Decoders reject truncated streams, trailing bytes, bad magic/version/target,
non-zero flags/reserved bytes, unknown opcodes, wrong payload lengths, invalid
booleans, non-canonical UTF-8 (byte-exact round-trip via `bytes.from_text`),
non-byte/non-integer byte lists, and declared counts past the stream limits.
For `tui` streams, text fields additionally reject NUL, C0/C1 control
characters (including ESC and DEL), and bidirectional override/isolate/mark
characters to prevent terminal escape injection. Validation diagnostics are
bounded and never echo untrusted target or event/command type strings; call
`last_error()` to inspect the most recent rejection. Only the documented public
API is exported; internal byte/validation helpers remain private. Encoders never
mutate their input lists or records.

## Tests

```sh
rb test tests/gui_wasm_bridge_test.rbl
```

The suite covers roundtrips for every draw command and event, canonical UTF-8
byte-length encoding and malformed sequence rejection, all three targets,
deterministic/idempotent output, immutability, finite-integer and NaN/Infinity
handling, exact security cap boundaries (`MAX_COMMANDS`, `MAX_EVENTS`,
`MAX_TEXT_BYTES`, `MAX_STREAM_BYTES`), error-identity assertions for negative
tests, bounded diagnostics, TUI control/bidi injection rejection, nil/empty
inputs, zero-size/negative geometry, and malformed stream rejection.
