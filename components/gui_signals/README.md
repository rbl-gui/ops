# gui_signals

Pure-Redblue reactive state primitives for the GUI track.

`gui_signals` provides fine-grained signals, lazily memoized computed derivations,
effects, explicit and callback batching, and a bounded cycle/flush guard. All
state is value-semantic and closures are used only for runtime handles and
callbacks. The module is target-agnostic and ships helpers for TUI status lines,
`rbos` framebuffer command streams, and WASM DOM command streams.

## Targets

- `tui` — `sg_tui_status`, `sg_tui_bar`, `sg_truncate_text`, `sg_text_metrics`
- `rbos-fb` — `sg_normalize_rect`, `sg_rbos_commands`
- `wasm` — `sg_wasm_commands`, `sg_wasm_json`

## Manifest

```toml
name = "gui_signals"
version = "0.1.0"
license = "MIT"
targets = ["tui", "rbos-fb", "wasm"]
```

## Runtime API

Create an isolated runtime with `sg_new()` (default 100 flush rounds) or
`sg_new_with(max_rounds)` (clamped to `1..1000`). Each runtime is a function
handle; pass it as the first argument to every operation. Multiple runtimes are
independent.

### Nodes

- `sg_signal(rt, name, initial)` — create a reactive signal, returns id.
- `sg_computed(rt, name, fn)` — create a lazy computed derivation; `fn(runtime)`
  reads dependencies with `sg_read`. Returns id.
- `sg_effect(rt, name, fn)` — create an effect; runs immediately when outside a
  batch and re-runs when its tracked dependencies change. Returns id.
- `sg_read(rt, id)` — tracked read; lazily evaluates stale computeds.
- `sg_peek(rt, id)` — untracked raw read without evaluating computeds.
- `sg_set(rt, id, value)` — write a signal; returns `yes` only when the value
  changed. Equality is structural (`is`). Flushes effects unless batched.
- `sg_dispose(rt, id)` — mark a node disposed; reads still return the last value,
  writes and scheduling stop.

### Batching

- `sg_batch(rt, fn)` — run `fn(runtime)` inside a batch and flush once at the
  end. Returns `{ ok, value, error }`; callback errors are contained.
- `sg_batch_begin(rt)` / `sg_batch_end(rt)` — manual nesting; `batch_end` flushes
  at depth zero.
- `sg_flush(rt)` — explicit bounded flush of pending effects.

### Inspection

- Per-node: `sg_kind`, `sg_name`, `sg_version`, `sg_runs`, `sg_deps`,
  `sg_error`, `sg_dirty`, `sg_disposed`, `sg_scheduled`.
- Runtime: `sg_node_count`, `sg_cycle_count`, `sg_batch_depth`,
  `sg_flush_rounds`, `sg_last_error`, `sg_errors`, `sg_clear_errors`.
- Aggregates: `sg_health(rt)` returns `{ ok, errors, cycle_count, pending,
  batch_depth, flushing, node_count, max_rounds }`; `sg_stats(rt)` adds counters
  for signals/computeds/effects, reads, writes, effect runs and flushes;
  `sg_snapshot(rt)` returns node descriptor records.
- `sg_error(rt, id)` returns the node's recorded error message or `nothing`.

## Guarantees and Limits

- Computed nodes track dependencies dynamically and are memoized until a
  dependency version changes.
- Changes inside a batch are coalesced; effects observe one consistent final
  state (no diamond glitches) because computed values are evaluated lazily
  against the current signal values.
- Computed cycles (direct or indirect, including self-reads) are detected via
  the evaluation stack and `computing` flag, increment `sg_cycle_count`, record
  an error, and return `nothing` instead of recursing forever. Evaluation is
  additionally bounded to 128 nested frames.
- Effects that keep writing signals are bounded by `max_rounds`; exceeding it
  records an error and drains the pending queue. Callback runtime errors are
  caught and reported through node errors / `sg_last_error`.
- Maximum 4096 nodes per runtime (`sg_signal`/`sg_computed`/`sg_effect` return
  `0` and record `node limit reached` beyond that); error list keeps the most
  recent 64 messages; at most 256 runtimes are active, after which `sg_new*`
  returns an inert handle with type-safe defaults.
- Non-finite or out-of-range numeric inputs (including NaN/Infinity/overflow
  attempts) are rejected by finite guards; viewport and rect coordinates are
  clamped to `100000` and `sg_tui_bar` width to `200`.
- Invalid ids and invalid arguments return safe defaults (`nothing`, `no`, `0`,
  `""`, `[]`, `"unknown"`) and record errors where appropriate.
- Values may be `nothing`, numbers, text (UTF-8), lists, records or functions;
  comparisons are deep structural equality.

## Target Helpers

- `sg_text_metrics(value)` — returns `{ text, chars, bytes, graphemes, empty }`.
- `sg_truncate_text(value, max_graphemes)` — grapheme-safe truncation; returns
  `""` for non-text or invalid width.
- `sg_tui_bar(ratio, width)` — ASCII bar using `#` and `.`, ratio clamped to
  `0..1`, width clamped to `0..200`.
- `sg_signal_ratio(rt, id)` — numeric value clamped to `0..1`, or `0`.
- `sg_tui_status(rt, id, width)` — `"name: value"` truncated to width graphemes;
  empty for non-readable nodes or invalid width.
- `sg_normalize_rect(rect, viewport_w, viewport_h)` — clips `{ x, y, w, h }` to
  the viewport and returns `{ x, y, w, h, visible, viewport_w, viewport_h }`.
- `sg_rbos_commands(rt, id, viewport_w, viewport_h, rect)` — emits `clear`, a
  clipped `rect`, and a `fill_rect` proportional to the signal ratio.
- `sg_wasm_commands(rt, id, label)` — emits `bind_text` and `set_attribute`
  commands targeting `#label` (or `#signal-<id>` when empty); labels are
  truncated to 64 graphemes.
- `sg_wasm_json(rt, id, label)` — JSON encoding of `sg_wasm_commands`.

## Testing

```sh
rb test components/gui_signals/tests/gui_signals_test.rbl
rb test components/gui_signals/src/gui_signals.rbl
../ops-core/verify.sh gui_signals
```

Note: Redblue executes `test "..."` blocks in isolation, so both the test suite
and the self-test block embed the implementation definitions inside the test
block. The top-level definitions remain the module API for `rb run` and
embedding.
