# gui_widget_button

Pure-Redblue core interactive controls: `button`, `toggle`, `checkbox`, `radio`, and `switch`. Targets TUI text, `rbos` framebuffer command streams, and compact WASM command streams.

## Features
- Constructors: `create(kind, id, label, opts)`, `create_button`, `create_toggle`, `create_checkbox`, `create_radio`, `create_switch`, `with_options`.
- Immutable state updates: `set_rect`, `set_checked`, `set_value`, `set_label`, `set_disabled`, `press`, `select_radio_in_group`.
- Half-open hit-testing (`hit_test`) and pointer/keyboard event handling (`handle_event`) with disabled and miss semantics.
- Strict geometry validation: finite numbers only, non-negative dimensions, range caps, zero-size widgets render no geometry and never hit.
- UTF-8 grapheme-safe clamping for IDs, labels (64 graphemes), values (256), and groups (64); byte-splitting is avoided.
- Target renderers:
  - `render_tui(widget)` -> `{ok, text, width, widget_id}` using `[x]`, `(o)`, `[ON]/[OFF]` state markers.
  - `render_rbos_fb(widget, frame)` -> clipped `fill_rect`/`draw_text` framebuffer command list.
  - `render_wasm(widget)` -> widget state, optional rect, and TUI text command stream.

## Usage
```redblue
import gui_widget_button as wb

let button = wb.set_rect(wb.create_button("save", "Save").widget, 8, 8, 32, 3).widget
let click = wb.handle_event(button, {type: "click", x: 12, y: 9})
# click.handled == yes, click.action == "press"

let check = wb.press(wb.create_checkbox("auto", "Auto").widget)
# check.widget.checked == yes

let frame = wb.render_rbos_fb(button, {width: 80, height: 24})
let commands = wb.render_wasm(button).commands
```

## Safety and edge cases
All functions return `{ok: no, error: ...}` for malformed widgets, events, options, or geometry instead of throwing. Input widgets are never mutated: updates return new records. Radio group selection only affects radios in the matching non-empty group and preserves all other entries. Disabled widgets emit no activation or state change.
