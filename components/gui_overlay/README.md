# gui_overlay

Pure-Redblue overlay layer implementing a modal/dialog stack, a timed toast queue, and edge-flipping popover positioning for TUI, `rbos` framebuffer, and WASM command-stream targets.

## Features
- **Modal & Dialog state** — immutable push/pop/close/focus transitions, focus cycling, keyboard activation (`escape`, `tab`, `shift+tab`, `enter`/`space`), action buttons, and bounded stack size (64 modals).
- **Dialog helpers** — dialog descriptors with sanitized actions, default `OK` action when none supplied, and deterministic button rectangles (`modal_buttons`).
- **Toast queue** — FIFO queue with max visible slots, default/sticky durations, pause/resume, tick-based expiry, dismissal, progress ratio, queue cap (256), and viewport-aware layouts in four corners.
- **Edge-flipping popover positioning** — prefers the requested side, flips to the opposite side when blocked, considers perpendicular sides when neither vertical/horizontal side fits, shifts/clamps inside viewport margins, clamps oversize popovers, and computes clamped arrow coordinates.
- **Target renderers** — grapheme-safe TUI cell composition (`render_tui` / `render_tui_lines`), `rbos-fb` visual primitives (`render_rbos_fb` / `fb_frame`), WASM visual primitives (`render_wasm` / `wasm_frame`), and high-level WASM semantic events (`wasm_commands`).
- **Sanitization** — every public entry point handles `nothing`, wrong types, non-finite/huge numbers, negative/zero rectangles, and empty viewports without crashing.

## Usage

```redblue
import gui_overlay as ov

let vp = {x: 0, y: 0, width: 120, height: 40}
let state = ov.new_state({max_visible: 3, default_duration_ms: 3000})

# Push a dialog and focus the second action with Tab.
let dialog = ov.make_dialog("confirm", ov.center_rect(40, 14, vp), {
  title: "Delete?",
  body: "This cannot be undone.",
  actions: [
    {id: "cancel", label: "Cancel"},
    {id: "delete", label: "Delete", primary: yes}
  ]
})
set state to ov.push_modal(state, dialog)
set state to ov.focus_next(state)
let key_result = ov.handle_modal_key(state, "enter")
# key_result.action == "delete", key_result.closed_id == "confirm"
set state to key_result.state

# Enqueue and age a toast.
let queue = ov.enqueue_toast(state.toasts, "Deleted", "success", {})
set queue to ov.tick_toasts(queue, 500)

# Place a popover that flips above an anchor near the bottom edge.
let pop = ov.make_popover("menu", {x: 96, y: 34, width: 16, height: 5}, "Actions", {
  width: 40, height: 12, preferred_side: "bottom"
})
let placement = ov.place_popover(pop, vp)
# placement.side == "top", placement.flipped == yes
```

Use `ov.flatten_state_parts(modals, active, queue, popovers, z)` to assemble a state record after updating the embedded toast queue directly, or just use `ov.sanitize_state` to reassemble raw records.

## Rendering

```redblue
let fb   = ov.render_rbos_fb(state, vp, {})   # target = "rbos-fb"
let wasm = ov.render_wasm(state, vp, {})       # target = "wasm"
let tui  = ov.render_tui_lines(state, vp, {})  # list of grapheme-aligned rows
let wire = ov.wasm_commands(state, vp, {})     # semantic begin/backdrop/modal/toast/popover/end events
```

### Popover placement rules
1. The inner viewport is `viewport` inset by `margin`.
2. Oversized popovers are clamped to the inner viewport dimensions (marking `clamped = yes`, `fits = no`).
3. Candidate order is preferred side, opposite side, then perpendicular sides. The first side whose primary axis fits wins; otherwise the side with the most available primary space wins.
4. Cross-axis alignment (`start`, `center`, `end`) is applied and then clamped to the inner viewport; `shifted` reports any coordinate change.
5. `arrow_x` / `arrow_y` are relative to the popover rectangle edge and are clamped by `arrow_margin`.

### Layout & bounds
- Coordinates and extents are clamped to `[-1000000, 1000000]`; rectangles never have negative width/height.
- Modals: up to 64; actions: up to 32; focus ids: up to 64; popovers: up to 32; toasts: up to 256 with up to 32 visible.
- TUI output is capped at `160 x 60` cells while remaining grapheme-safe for UTF-8/emoji text (cell-width aware, not grapheme-count aware).
- Text is capped and stripped of control/escape/bidi/hidden-format characters; ID fields are capped at 256 cells and color fields must be strict hex (`#RGB`, `#RGBA`, `#RRGGBB`, `#RRGGBBAA`).
- All generated rectangles, including inset, union, and action-button rectangles, are clamped back to the canonical coordinate/extent bounds.
- Geometry is half-open: `rect_contains(rect, x, y)` excludes the right/bottom edges.

## Tests

```sh
cd components/gui_overlay
rb test
# or from the orchestrator workspace:
ops-core/verify.sh gui_overlay
```
