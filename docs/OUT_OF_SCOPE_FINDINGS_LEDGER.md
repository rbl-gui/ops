# Out-of-Scope Findings & Upstream Core Blockers Ledger

Entries logged here follow `AGENTS.md` Section "Out-of-Scope Findings & Defect Protocol"
and `docs/FUTURE_ROADMAP_AND_DEFERRED.md` Section 31.1 (`[BLOCKED_BY_CORE]` / `[COMPILER_REGRESSION]`).

| ID | Status | Target Component | Summary | Reproduction Snippet | Upstream Link |
|---|---|---|---|---|---|
| gui-018-record-field-count | `[BLOCKED_BY_CORE]` | gui_scroll_list | No runtime record field-count primitive without materializing `keys(record)`; bounded record rejection cannot avoid key-list allocation upstream. | `let r = collections.namedtuple(names, vals); keys(r)` | See `docs/ledger/gui_scroll_list.md` |
| gui-002-rbos-fb-abi | `[BLOCKED_BY_CORE]` | gui_color | Redblue exposes no native rbos framebuffer/pixel rasterizer ABI; `render_rbos_fb`/`fb_frame` emit the bounded documented command stream (`target: "rbos-fb"`). | `import gui_color as gc; let f = gc.render_rbos_fb(["#ff0000"], {width: 20}); expect f.target to be "rbos-fb"` | See `docs/ledger/gui_color.md` |
| gui-002-wasm-abi | `[BLOCKED_BY_CORE]` | gui_color | Redblue exposes no WASM export/ABI metadata or DOM/canvas host bridge; `render_wasm`/`wasm_frame` emit the bounded documented command stream (`target: "wasm"`). | `import gui_color as gc; let f = gc.render_wasm(["#ff0000"], {width: 20}); expect f.target to be "wasm"` | See `docs/ledger/gui_color.md` |
