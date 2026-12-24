# Out-of-Scope Findings & Upstream Core Blockers Ledger

Entries logged here follow `AGENTS.md` Section "Out-of-Scope Findings & Defect Protocol"
and `docs/FUTURE_ROADMAP_AND_DEFERRED.md` Section 31.1 (`[BLOCKED_BY_CORE]` / `[COMPILER_REGRESSION]`).

| ID | Status | Target Component | Summary | Reproduction Snippet | Upstream Link |
|---|---|---|---|---|---|
| gui-014-runtime-pixel-buffer | `[BLOCKED_BY_CORE]` | `gui_rbos_fb` | Pure Redblue has no in-place list element assignment, list slice/splice, or native mutable pixel buffer; any single-pixel edit requires rebuilding the flat `pixels` list in O(width*height), so large declared dimensions (up to `max_pixels_value()` = 1,000,000) remain impractical in the current interpreter. Segmented row copies, no-op elision, and single-pass dirty blitting reduce redundant work, but upstream mutable byte-buffer / framebuffer primitives are needed for large surfaces. | `let a = [1, 2]; set a[0] to 9` -> `ParserError: Expected 'to' but got LeftBracket`; `let f = fb.new_framebuffer_with(200, 200, {}); fb.fb_set_pixel(f, 1, 1, 1)` rebuilds 40,000 list entries. | `docs/ledger/gui_rbos_fb.md` |
