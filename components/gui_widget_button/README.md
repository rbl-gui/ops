# gui_widget_button

Pure-Redblue core interactive controls (`gui-016`): Button, Toggle, Checkbox,
Radio (single and option group), and Switch. State transitions are immutable and
all rendering targets share the same normalized state.

## Targets

- **tui** — grapheme-safe single-line and radio-group text rendering.
- **rbos-fb** — framebuffer command stream (`render_rbos_fb`, `fb_frame`).
- **wasm** — identical deterministic command stream with target `"wasm"`
  (`render_wasm`, `wasm_frame`).

## State model

A state value is a plain record. Every public entry point normalizes through
`clamp_state(state)`:

| Field | Meaning |
|---|---|
| `kind` | `"button"`, `"toggle"`, `"checkbox"`, `"radio"`, or `"switch"` |
| `label` | sanitized single-line label (<= 4096 graphemes) |
| `checked` | `yes` / `no` (derived for radio from `selected`) |
| `selected` | selected radio option index or `nothing` |
| `options` | copied list of radio option labels (<= 512 entries) |
| `pressed` | pointer/key is currently held down |
| `focused` | keyboard focus |
| `hovered` | pointer hover |
| `disabled` | disabled controls ignore interaction and render disabled colors |

## Constructors and transitions

- `new_button(label)`
- `new_toggle(label, initial_checked)`
- `new_checkbox(label, initial_checked)`
- `new_radio(label)` — single radio option, initially selected
- `new_radio_group(options, selected_index)`
- `new_switch(label, initial_checked)`
- `press(state)`, `release(state)`, `click(state)` / `activate(state)`
- `toggle(state)`, `set_checked(state, value)`
- `focus(state)`, `blur(state)`, `hover(state)`, `unhover(state)`
- `set_disabled(state, value)`, `disable(state)`, `enable(state)`
- `select_option(state, index)`, `next_option(state)`, `prev_option(state)`
- `selected_option(state)`, `option_at(state, index)`
- `handle_key(state, key)` — space/enter activates; arrows move radio groups;
  escape blurs

State updates return fresh records and never mutate the input state or its
option list. Disabled controls never change checked/selected/pressed/focus.

## TUI API

- `widget_text(state)` — `[Label]`, `(ON) Label`, `[x] Label`, `(*) Label`,
  `<ON> Label`
- `entry_text(state, index)` — `(*) Option` / `( ) Option`
- `tui_lines(state, width)`, `render_tui(state, width)`
- `tui_many(states, width)`, `render_tui_many(states, width)`
- Display-cell-aware helpers: `safe_text`, `sanitize_line`, `spaces`,
  `text_width`, `truncate_text`, `fit_text`, `marker_text`

All text helpers measure terminal display cells (wide CJK/emoji, combining and
ZWJ clusters) and never slice byte offsets. Control, C0/C1, bidi, Unicode tag
(U+E0000..U+E007F), variation-selector supplement (U+E0100..U+E01FF), and other
format characters are sanitized scalar-by-scalar to spaces for single-line
display, including controls attached to a preceding grapheme cluster. TUI output
is capped per call by line, grapheme, and display-cell budgets
(`max_tui_lines_value`, `max_tui_graphemes_value`); normalized option text is
capped by `max_options_text_value`.

## Framebuffer / WASM API

- `sanitize_layout(layout)`
- `render_rbos_fb(state, layout)`, `render_wasm(state, layout)`
- `fb_frame(state, layout)`, `wasm_frame(state, layout)`

Frames return:

```
{target, kind, width, height, checked, selected, disabled, label, commands}
```

Commands use primitive operations only:

- `fill_rect` `{op, x, y, width, height, color}`
- `push_clip` `{op, x, y, width, height}`
- `pop_clip` `{op}`
- `draw_text` `{op, x, y, width, height, text, color}`

Zero or negative frame dimensions emit an empty command list. Layout records
accept optional fields (all sanitized and bounded): `x`, `y`, `width`,
`height`, `padding`, `gap`, `line_height`, `background`, `foreground`,
`checked_background`, `checked_foreground`, `disabled_background`,
`disabled_foreground`, `hover_background`, `pressed_background`,
`focus_color`.

Multi-option radio states render one row per visible option clipped to the
frame height. Command streams are bounded per call by
`max_frame_commands_value` and `max_frame_text_value` (display cells of emitted
text), always closing with `pop_clip`. Focused enabled widgets add a 1-pixel
focus underline after the clip pop when the budget allows. Disabled widgets
suppress checked/pressed/hover colors and focus decoration.
