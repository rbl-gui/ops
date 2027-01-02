# gui_overlay

Pure-Redblue overlay primitives for TUI, rbos framebuffer (`rbos-fb`), and WASM command-stream targets:

- **Modal**: validated creation, open/close state, viewport-clamped centered layout with backdrop and body rects, and target-aware draw commands.
- **Dialog**: buttoned modal dialog with wrapping selection, confirm/cancel results, clipped layout, and target-aware draw commands.
- **Toast queue**: immutable severity queue with `max_visible` caps, TTL expiry, sticky toasts (`ttl_ms = 0`), dismiss by id, edge-aware stacking with direction flipping, and draw commands.
- **Popover placement**: edge-flipping positioning for `top`, `bottom`, `left`, and `right` preferred sides with cross-axis clamping, viewport-margin enforcement, and oversized-popover clipping.

All numeric inputs are validated for finiteness and safe-integer bounds (NaN, overflow, and fractional queue counts are rejected), rectangles are clamped to non-negative integer bounds, and malformed records are handled without unbounded loops. State transitions deep-copy nested button lists and toast records, rendered text strips ANSI sequences and unsafe control/format codepoints while using Unicode display width for layout, toast queues are capped at 256 retained records, and popover/stack flipping only reports a flip when the alternate side actually fits.

## Example

```redblue
import gui_overlay as ov
set modal to ov.open_modal(ov.create_modal("settings", "Settings", 40, 12).modal).modal
set frame to ov.modal_commands(modal, 120, 40, 4, "rbos-fb")
set pop to ov.place_popover({x: 90, y: 36, w: 8, h: 2}, 24, 8, 120, 40, "bottom", 2, 2)
```
