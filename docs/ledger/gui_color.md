# gui_color upstream findings

| ID | Status | Target Component | Summary | Reproduction Snippet | Upstream Link |
|---|---|---|---|---|---|
| gui-002-rbos-fb-abi | `[BLOCKED_BY_CORE]` | gui_color | The Redblue runtime exposes no native `rbos` framebuffer surface, pixel buffer, or rasterizer primitive. `render_rbos_fb`/`fb_frame` therefore emit the documented in-memory command stream (`fill_rect`/`push_clip`/`draw_text`/`pop_clip`) with clipping and no host binding until core supplies a framebuffer ABI. | `import gui_color as gc; let f = gc.render_rbos_fb(["#ff0000"], {width: 20}); expect f.target to be "rbos-fb"` | Redblue runtime |
| gui-002-wasm-abi | `[BLOCKED_BY_CORE]` | gui_color | The Redblue runtime exposes no WASM export/ABI metadata or DOM/canvas host bridge. `render_wasm`/`wasm_frame` therefore emit the same bounded command stream tagged `target: "wasm"` rather than executable module exports until core provides a WASM target ABI. | `import gui_color as gc; let f = gc.render_wasm(["#ff0000"], {width: 20}); expect f.target to be "wasm"` | Redblue runtime |
