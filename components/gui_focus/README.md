# gui_focus

Pure-Redblue focus management for the `gui` component track. The component is
headless and value-semantic, so it runs unchanged on TUI, `rbos` framebuffer
and WASM command-stream targets.

## Features

- Focusable item records with ordered tab indices, geometry, visibility,
  enabled state, trap membership and optional group scopes.
- Deterministic tab order: `order`, then vertical position, then horizontal
  position, then original list order.
- Tab / Shift+Tab navigation with optional wrapping; wrapping is forced inside
  an active focus trap so focus cannot escape a modal.
- Focus traps with nesting, remembered return focus, pop/release and Escape
  handling.
- Directional arrow-key spatial navigation (nearest candidate with primary and
  perpendicular scoring), arrow wrapping, and trap/scope confinement.
- Focus history and back navigation.
- Key handling for TUI/WASM input streams.
- Render command builders for `tui`, `rbos-fb` and `wasm`, plus an escaped
  WASM text command stream and a TUI status summary.
- Hardening for empty/nil/non-record inputs, duplicate IDs, zero-size and
  negative rectangles, disabled/hidden items, UTF-8 identifiers and extreme
  finite coordinates near `1e308`.
- Bounded iteration for large tab deltas (`focus_move` caps at 1024 steps) and
  trap nesting (`push_trap` caps at depth 64).
- State consistency hardening: O(n log n) sort-based scoped item deduplication
  (valid duplicates win over shadowing invalid ones, without quadratic scans),
  paired trap/return-stack pruning when items or scopes change, malformed
  trap-stack normalization, bounded revisions with history-mutating revision
  bumps, fail-closed boolean flags, finite-number guards, complete
  control/Unicode escaping in WASM streams and status labels, safe
  `scoped_bounds` over malformed rectangles, raw space-key activation, and
  linear-step `focus_move` with symmetric fraction truncation, exported
  `normalize_items`, focusable-duplicate recovery on unnormalized input, and
  complete Unicode format-control escaping (including Egyptian hieroglyph
  format controls and tag characters), bounded scanning of crafted oversized
  raw trap stacks, and focus validation so phantom or out-of-scope focus in
  crafted/decoded manager state never leaks into snapshots, history, return
  stacks, status serialization or no-op results.

## Manifest

`rb.toml` declares `license = "MIT"` and targets `["tui", "rbos-fb", "wasm"]`.

## Public API (selection)

- Construction/items: `make_focus_item`, `make_focus_item_full`,
  `new_focus_manager`, `empty_focus_manager`, `normalize_items`,
  `item_focusable`.
- Focus: `focus`, `blur`, `clear_focus`, `focus_first`, `focus_last`,
  `focus_next`, `focus_prev`, `focus_tab`, `focus_move`, `focus_back`,
  `focus_history`.
- Arrow navigation: `focus_direction`, `focus_left`, `focus_right`,
  `focus_up`, `focus_down`.
- Traps and scopes: `push_trap`, `pop_trap`, `release_traps`, `active_trap`,
  `trap_depth`, `is_trapped`, `set_scope`, `clear_scope`.
- Order/config: `focus_order_items`, `focus_order_ids`, `set_wrap`,
  `set_wrap_tab`, `set_wrap_arrows`, `replace_items`, `focus_snapshot`.
- Input and rendering: `handle_key`, `focus_render_commands`,
  `tui_focus_commands`, `rbos_focus_commands`, `wasm_focus_commands`,
  `wasm_focus_stream`, `tui_focus_status`, `scoped_bounds`.

## Tests

```sh
cd components/gui_focus
rb test
```

or from the repository root:

```sh
rb test components/gui_focus/tests/gui_focus_test.rbl
```
