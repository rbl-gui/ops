# gui_rbos_fb upstream blockers

## `[BLOCKED_BY_CORE]` Mutable pixel buffer / in-place list updates

Pure Redblue lists are immutable and the language has no in-place list element
assignment, slice, or splice builtin (`set a[0] to 9` is a parser error).
`gui_rbos_fb` therefore stores framebuffer pixels as a flat immutable list and
every single-pixel edit must rebuild all `width * height` entries. Even with
segmented row copies, no-op elision, and single-pass dirty blitting, the
declared `max_pixels_value()` ceiling of 1,000,000 pixels is impractical under
the current interpreter; interactive surfaces should stay small until upstream
provides a native mutable byte-buffer / framebuffer primitive (or compiler
optimization for persistent list updates).
