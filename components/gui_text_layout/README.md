# gui_text_layout (gui-010)

Pure-Redblue text layout component providing UTF-8 aware wrapping, ellipsis
truncation, line metrics, and caret/hit-test offset mapping. It is headless and
emits pure data records/command streams for `tui`, `rbos-fb` (framebuffer), and
`wasm` targets.

## Features
- Grapheme-safe UTF-8 measurement and slicing (combining marks, emoji, CJK width).
- Codepoint/grapheme/UTF-8 byte offset conversions.
- Word wrapping with hard-break fallback for long words, preserved blank lines,
  and optional multi-line ellipsis.
- Layout records with source char/grapheme spans per line.
- Line box metrics: `x`, `y`, `width`, `height`, `ascent`, `descent`, `leading`,
  `baseline`.
- Caret rectangle mapping from char/grapheme offsets and point-to-offset hit
  testing, with clamping for out-of-range coordinates/offsets.
- Target command builders for TUI cell grids, `rbos-fb` pixels, and WASM
  command streams.

## API Overview
```redblue
import gui_text_layout as gtl

set layout to gtl.layout_text("hello world", 8, 2, "…")
set lines to gtl.wrap_text("hello world", 8)
set ell to gtl.ellipsize_text("hello world", 8, "…")
set m to gtl.measure_layout(layout, 14, 11, 3)
set caret to gtl.caret_rect(layout, 6, 14, 11, 3, 0, 0)
set hit to gtl.offset_at_point(layout, 24, 2, 14, 11, 3, 0, 0)
set cmds to gtl.tui_commands(layout, 0, 0, 14, "white")
```

Invalid/nil inputs are sanitized (non-text becomes empty text, non-positive
widths/lines produce empty layouts, offsets and coordinates clamp safely).
Finite numeric bounds cap widths, line heights, line counts (100000), and
caret offset domains (10000000, independent of the line cap); non-finite
arithmetic is rejected by the Redblue VM before reaching the component.
Wrapping and hard-breaking always advance per grapheme, so malformed sizes
cannot cause unbounded loops. Wrap spaces preserve their original Unicode
graphemes (including combining clusters and wide spaces such as U+3000) in
emitted lines so displayed widths agree with `string_width`; only tabs are
normalized to a single ASCII space, while `string_width_with_tabs` expands tabs
per tab stop and reports the widest line. Caret, hit-test, and offset-map
queries clamp to span boundaries and report `clamped` when source offsets fall
in trimmed or ellipsized regions. Line records with missing or wrongly typed
fields are read defensively so caret, hit-test, and command queries never throw.

## Target Support
- `tui`: records with `row`/`col` cell coordinates plus text and style.
- `rbos-fb`: records with pixel-aligned `pixel_x`/`pixel_y`, baseline and
  ascent/descent metrics for framebuffer text blitting.
- `wasm`: serializable record array with identical layout fields and
  `op = "draw_text"` for host bridge command streams.
