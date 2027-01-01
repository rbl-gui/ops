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
`sg_new_with(max_rounds)` (clamped to `1..1000`). Each runtime is a closure
handle carrying a private registry brand; pass it as the first argument to every
operation. Multiple runtimes are independent.

- `sg_free(rt)` — release a runtime and invalidate its handle (returns `yes` /
  `no`). Freed handle IDs are recycled with a new generation; stale handles are
  rejected by every API and never resurrect the new runtime at the same slot.
- `sg_runtime_count()` — current number of live runtimes.
- At most 256 runtimes may be live at once. Past that cap `sg_new*` returns an
  inert handle whose operations yield safe defaults (`0`, `nothing`, `no`, `[]`,
  `""`, `"unknown"`, `{ ok: no, ... }`) without allocating state.
- Forged or foreign closures cannot impersonate a runtime: the brand must match
  both the registered handle object and its generation.

### Nodes

- `sg_signal(rt, name, initial)` — create a reactive signal, returns id.
- `sg_computed(rt, name, fn)` — create a lazy computed derivation; `fn(runtime)`
  reads dependencies with `sg_read`. Returns id.
- `sg_effect(rt, name, fn)` — create an effect; runs immediately when outside a
  batch and re-runs when its tracked dependencies change. Returns id.
- `sg_read(rt, id)` — tracked read; lazily evaluates stale computeds. Reading a
  disposed or failed node returns `nothing` and records an error where relevant.
- `sg_peek(rt, id)` — untracked raw read without evaluating computeds; disposed
  or unknown ids record an error and return `nothing`.
- `sg_set(rt, id, value)` — write a signal; returns `yes` only when the value
  changed. Equality is structural (`is`). Flushes effects unless batched.
- `sg_dispose(rt, id)` — dispose a node, clearing its callback/value/error/deps,
  invalidating dependents, removing reverse edges, and recycling its slot with
  a new generation id so stale ids can never alias a new node. Disposed nodes
  report `"unknown"` / `""` metadata, return safe defaults from target helpers,
  and stop accepting reads/writes. `sg_runs` preserves the historical run count
  of a disposed effect.

### Batching

- `sg_batch(rt, fn)` — run `fn(runtime)` inside a batch and flush once at the
  end. Returns `{ ok, value, error }`; callback errors are contained.
- `sg_batch_begin(rt)` / `sg_batch_end(rt)` — manual nesting up to depth 64;
  `batch_end` flushes at depth zero. Manual ends cannot close managed callbacks.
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
  dependency version changes. A thrown callback clears any cached value,
  increments the version, records the error, and preserves old plus partially
  read dependencies so later inputs can recover. Repeated reads of a failed
  computed do not re-run the callback until a dependency changes.
- Writes during computed evaluation mark the computed as still dirty
  (`invalidated`), so it re-evaluates before returning a stale cached value.
  Reentrant flushes are deferred while an evaluation stack is live. Callback
  batch-state leaks are detected and rolled back for both computed and effect
  callbacks.
- An effect that throws keeps its prior dependencies merged with any newly read
  dependencies, so it can still recover when an earlier dependency changes.
- Changes inside a batch are coalesced; effects observe one consistent final
  state (no diamond glitches) because computed values are evaluated lazily
  against the current signal values.
- Computed cycles (direct or indirect, including self-reads) are detected via
  the evaluation stack and `computing` flag, increment `sg_cycle_count`, record
  an error, and return `nothing` instead of recursing forever. Evaluation is
  additionally bounded to 128 nested frames and each computed/effect tracks at
  most 512 dependencies; a signal holds at most 1024 reverse dependent edges.
  Manual batches are bounded to depth 64 and unbalanced callback state is
  reverted.
- Effects that keep writing signals are bounded by `max_rounds`; exceeding it
  records an error and drains the pending queue. Callback runtime errors are
  caught and reported through node errors / `sg_last_error`.
- Maximum 4096 active nodes per runtime (`sg_signal`/`sg_computed`/`sg_effect`
  return `0` and record `node limit reached` beyond that); disposed slots are
  recycled with generation-safe ids; error list keeps the most recent 64
  messages; at most 256 runtimes are active, and `sg_free` releases slots for
  reuse with a new generation.
- `sg_snapshot(rt)` is bounded to 512 node entries; each entry includes at most
  128 dependency ids and its `value` is bounded to 1024 characters (non-scalar
  values render as safe descriptors such as `<function>`, `<record>`, `<list>`,
  or bounded text). Snapshot entries never include raw callbacks.
- Operation names are cleaned/limited to 128 graphemes, error messages to 512,
  `sg_truncate_text` to 4096 graphemes, TUI output to 4096 cells,
  `sg_text_metrics` scans at most 8192 chars (`truncated: yes` when clipped),
  and TUI/WASM labels are sliced before grapheme conversion. Serialized values
  are capped at 1024 characters for WASM/snapshot payloads.
- Text handling validates UTF-8 strictly: overlong encodings, surrogate code
  points, and values above U+10FFFF are rejected rather than passed through.
  Control, bidi, zero-width, and invalid graphemes are dropped from TUI and safe
  rendered text. Width tables cover CJK, emoji, wide blocks (including
  U+1F200–U+1F2FF), combining marks (including U+20E3 and variation selectors
  U+E0100–E01EF), and keycap sequences.
- `sg_truncate_text` and `sg_tui_bar` validate finite numbers before any
  `floor` conversion. Viewport and rect coordinates are bounded only after
  unbounded/saturating clipping; a rect missing any of `x`, `y`, `w`, `h` is
  rejected as invisible. `sg_tui_bar` width is clamped to `200`.
- Invalid ids and invalid arguments return safe defaults (`nothing`, `no`, `0`,
  `""`, `[]`, `"unknown"`) and record errors where appropriate. Target helpers
  reject disposed nodes without recording render-time errors.
- Values may be `nothing`, numbers, text (UTF-8), lists, records, or functions;
  comparisons are deep structural equality. TUI and WASM helpers convert every
  value kind safely (functions render as `<function>`, records as `<record>`,
  lists with bounded elements, and cyclic/unprintable values never throw or
  allocate unbounded output). `sg_wasm_json` contains serialization errors and
  returns a valid JSON command array string.

## Target Helpers

- `sg_text_metrics(value)` — returns `{ text, chars, bytes, graphemes, empty,
  truncated }`, bounded to 8192 input chars.
- `sg_truncate_text(value, max_graphemes)` — grapheme-safe truncation; returns
  `""` for non-text or invalid width.
- `sg_tui_bar(ratio, width)` — ASCII bar using `#` and `.`, ratio clamped to
  `0..1`, width clamped to `0..200`.
- `sg_signal_ratio(rt, id)` — numeric value clamped to `0..1`, or `0`.
- `sg_tui_status(rt, id, width)` — sanitized `"name: value"` truncated to width
  terminal cells (CJK/emoji width 2, combining marks 0, controls removed);
  empty for non-readable nodes or invalid width.
- `sg_normalize_rect(rect, viewport_w, viewport_h)` — clips a complete
  `{ x, y, w, h }` rect (all four numeric keys required) to the viewport using
  saturating/unbounded arithmetic and returns
  `{ x, y, w, h, visible, viewport_w, viewport_h }`.
- `sg_rbos_commands(rt, id, viewport_w, viewport_h, rect)` — emits `clear`, a
  clipped `rect`, and a `fill_rect` proportional to the signal ratio.
- `sg_wasm_commands(rt, id, label)` — emits `bind_text` and `set_attribute`
  commands targeting `#signal-<id>-<encoded-label>` (or `#signal-<id>` when
  empty); labels are truncated to 64 graphemes and percent-style byte encoded
  (`_XX`) to a strict CSS identifier so hostile labels cannot inject selectors.
  Disposed/unknown nodes emit `[]`; text payloads are strictly sanitized and
  capped at 1024 characters.
- `sg_wasm_json(rt, id, label)` — JSON encoding of `sg_wasm_commands` with
  wrapped error containment; returns `"[]"` for disposed/unknown nodes.

## Testing

```sh
cd components/gui_signals
rb test tests/gui_signals_test.rbl
# from the ops root:
./ops-core/verify.sh gui_signals target-repo
```

Tests import the production module (`import gui_signals as sg`), which resolves
`modules/gui_signals.rbl`; keep that mirror byte-identical to
`src/gui_signals.rbl`.
