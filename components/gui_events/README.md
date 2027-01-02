# gui_events

Pure-Redblue pointer/keyboard event dispatcher with geometry hit-testing and capture/bubble propagation for TUI, `rbos` framebuffer, and WASM command-stream targets.

## Features
- Half-open pixel geometry: `sanitize_rect`, `rect_contains`, `rect_intersects`, `intersect_rects`, `inset_rect`, `union_rect`.
- Pointer and keyboard event builders/normalizers with finite-number guards, modifiers, and stable defaults.
- Hit-testing over nested node trees with z-order, clip rectangles, disabled/hidden nodes, `pointer_events: "none"`, and bounded traversal.
- Capture, target, and bubble dispatch with wildcard handlers, `stop_propagation`, `stop_immediate`, `prevent_default`, and `handled` flags.
- Target adapters: TUI text traces, `rbos-fb` overlay command streams, and compact WASM event command streams.

## Usage
```redblue
import gui_events as ge

let button = ge.make_node("button", {x: 10, y: 10, width: 80, height: 24})
let root = ge.make_node("root", {x: 0, y: 0, width: 320, height: 200}, {
  children: [button],
  handlers: [ge.handler("pointerdown", "bubble", to(ev, ctx)
    give {handled: yes}
  end)]
})

let result = ge.dispatch(root, ge.pointer_event("pointerdown", 20, 18))
# result.target_id == "button"
# result.path_ids == ["root", "button"]

let frame = ge.render_rbos_fb(root, ge.pointer_event("pointerdown", 20, 18), {width: 320, height: 200})
let wasm = ge.render_wasm(root, ge.key_event("keydown", "Enter"), {width: 320, height: 200})
```

## Dispatch model
1. Capture phase: root to target parent, handlers with phase `"capture"`.
2. Target phase: target node, handlers with phase `"target"`, `"capture"`, or `"bubble"` once each.
3. Bubble phase: target parent to root (unless `event.bubbles == no`), handlers with phase `"bubble"`.

Handlers receive `(event, context)`. Returning `nothing` leaves the event unchanged. Returning a record may set `stopped`/`stop_propagation`, `stop_immediate`, `prevent_default`/`default_prevented`, `handled`, or provide a full event patch (or `{event: patch}`). `stop_propagation` lets remaining handlers on the current node run; `stop_immediate` stops all further delivery.

All state transitions are immutable and never mutate input nodes, lists, or events; node construction and accessors defensively copy child/handler lists, and dispatch contexts receive copied node/path state. Text caps bound graphemes, codepoints, and UTF-8 bytes, including per-grapheme caps of 8 codepoints and 32 UTF-8 bytes. Traversal depth is capped at 64 levels, per-node children at 16384, per-node handlers at 256, and visited nodes at 200000 per hit test with partial results preserved at the visit cap. Raw nodes with oversized child/handler lists or malformed state fail closed at hit-test, lookup, and dispatch boundaries. Work and text-scan budgets apply to top-level normalization helpers as well as dispatch and adapters, resetting per top-level call. Duplicate or sanitizer-colliding node IDs fail closed for explicit target resolution. Handler patches cannot change `type` or `target` mid-dispatch.

Nested `dispatch`/`render_*` calls from handlers share a depth cap (8) and CPU work budget. Zero-size overlay frames return an empty dispatch result without running handlers. TUI and WASM trace output derives delivery counts and flags from validated deliveries rather than trusting a caller-supplied `delivered_count`.
