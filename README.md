# Redblue GUI Components (`rbl-gui/gui`)

Pure-`.rbl` GUI layout engine, reactive state, widgets, 2D canvas, TUI, `rbos` framebuffer, and WASM components for the **Redblue** programming language.

## Structure
- `components/<name>/rb.toml` — Component manifest and target backends (`tui`, `rbos-fb`, `wasm`)
- `components/<name>/src/<name>.rbl` — Pure-Redblue implementation
- `components/<name>/tests/<name>_test.rbl` — Unit, layout, and edge-case test suites
- `docs/OUT_OF_SCOPE_FINDINGS_LEDGER.md` — Missing native runtime/windowing primitives (`[BLOCKED_BY_CORE]`)
