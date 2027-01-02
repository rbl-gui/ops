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
Finite numeric bounds cap widths, line heights, line counts (100000), caret
offset domains (100000000, independent of the line cap), arbitrary coordinates
(1e11 input, keeping derived coordinates bounded), and offset-map output (200000 entries); non-finite values are rejected
explicitly by the component as well as by the Redblue VM. Wrapping and
hard-breaking always advance per grapheme, so malformed sizes cannot cause
unbounded loops. Tabs have a single centralized policy: `char_width` and
`string_width` measure a tab as one cell, emitted layout/ellipsis text expands
tab graphemes to an ASCII space (preserving attached combining marks), TUI
command text replaces remaining control/bidi characters with spaces and strips
ANSI CSI/OSC escape sequences, while `string_width_with_tabs` expands tabs per
tab stop and reports the widest line. Wrap spaces preserve their original
Unicode graphemes (including combining clusters and wide spaces such as U+3000)
in emitted lines so displayed widths agree with `string_width`. Caret, hit-test,
and offset-map queries clamp to span boundaries and report `clamped` when source
offsets fall in trimmed or ellipsized regions. Byte and character offset
conversions scan UTF-8 bytes in a single pass. Line records with missing,
inverted, or wrongly typed fields are normalized defensively so caret,
hit-test, and command queries never throw. Target command builders accept
optional trailing `ascent` and `descent` metrics (existing calls default to 0),
carry them into `baseline`/`ascent`/`descent`, preserve fractional `x`/`y`, and
set `pixel_aligned` on framebuffer commands only when the actual coordinates are
integral.

## Target Support
- `tui`: records with `row`/`col` cell coordinates plus text and style.
- `rbos-fb`: records with pixel-aligned `pixel_x`/`pixel_y`, baseline and
  ascent/descent metrics for framebuffer text blitting.
- `wasm`: serializable record array with identical layout fields and
  `op = "draw_text"` for host bridge command streams.
