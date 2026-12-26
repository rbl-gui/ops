# gui_theme

Pure-Redblue design tokens, built-in light/dark/high-contrast themes, and
immutable style inheritance for the TUI, rbos framebuffer, and WASM targets
(`gui-005`).

The module is self-contained and deterministic: every theme, style, and layout
input is sanitized/clamped before use, returned records are fresh, and malformed
values never raise or trigger unbounded work.

## Targets

- **tui** — ANSI truecolor SGR styling (`tui_style_sequence`, `tui_format`,
  `render_tui`, `render_tui_palette`, `theme_summary`).
- **rbos-fb** — framebuffer command stream (`sanitize_box_layout`,
  `render_rbos_fb`, `fb_frame`).
- **wasm** — themed frame and token command streams (`render_wasm`,
  `wasm_frame`, `wasm_commands`, `wasm_token_stream`, `to_css_variables`).

## Themes and tokens

Built-in themes are plain records with groups `colors` (23), `spacing` (7),
`radii` (6), `font` (11), `borders` (3), and `opacity` (3), for 53 tokens total.

- `dark_theme()`, `light_theme()`, `high_contrast_theme()`
- `theme_by_name(name)`, `theme_for_mode(mode)`, `auto_theme(mode)`
- `sanitize_theme(theme)`, `theme_tokens(theme)`
- `normalize_token_path(name)`, `token_get(theme, path)`, `token_or(theme, path, fallback)`
- Immutable derivation: `override_theme(base, overrides)`, `extend_theme`,
  `theme_with_color(theme, name, color)`
- Color helpers: `sanitize_color`, `color_or`, `is_color`, `is_transparent`,
  `override_color`, `resolve_style_color`, `normalize_hex_case`, `is_hex_body`,
  `hex_to_rgb`, `rgb_to_hex`, `mix_color`

`mode` is one of `dark`, `light`, or `high-contrast`; `contrast` is `normal` or
`high`. Aliases such as `hc`, `auto`, `fg`, `bg`, `muted`, `spacing.md`, and
`border.radius.md`, `border-radius-md`, and `font_size_lg` are normalized by
token lookup; `auto_theme({system: ...})` also accepts underscore/space variants
such as `"HIGH CONTRAST"`.

## Styles and inheritance

A resolved style record contains color, typography, layout, border, opacity,
and interaction fields. `default_style(theme)` returns all defaults.

- `resolve_style(theme, raw)` resolves tokens (`$name` or `token:name`),
  keywords, colors, metrics, and enums from defaults.
- `resolve_style_with_parent(theme, raw, parent)` and
  `inherit_style(theme, parent, raw)` apply inheritance rules: typography,
  color, text properties, and `cursor` inherit from the parent; layout/box
  properties reset to defaults unless set explicitly or marked `"inherit"`.
- `compute_style(theme, chain)` resolves a bounded chain (max 64 layers) of
  parent-to-child raw styles.
- `merge_styles(theme, base, patch)` / `style_patch` resolve a patch against a
  base style using the same inheritance rules (inheritable fields carry from
  base unless overridden; box fields reset unless set or `"inherit"`).
- `style_get(style, prop)`, `style_is_inherited(prop)`, `style_to_css(theme, raw)`

All numeric fields clamp to safe bounds (`4096` spacing/extent, `512` font
size, `64` border width, `100000` z-index, etc.). `is_finite_number` accepts
all finite IEEE-754 values (including magnitudes above `1e308`), and invalid
`clamp_whole`/`clamp_float` fallbacks are sanitized to finite bounded values.
Invalid colors/enums keep their fallbacks. Input records are never mutated.

Text helpers are UTF-8/grapheme-aware and bounded to 4096 graphemes; oversized
inputs are pre-truncated before trimming or grapheme splitting so attackers
cannot force large intermediate allocations or quadratic string growth. Control
characters (C0/C1 including ESC/BEL), Unicode line/paragraph separators
(U+2028/U+2029), and bidi/zero-width format controls are stripped from
single-line output; CR/LF/TAB become spaces. `is_hex_body` rejects non-text and
oversized inputs. Case-mapping and control-character tables are cached per
module import, and hex colors bypass full alias normalization in
`is_transparent`, keeping repeated sanitization bounded. `normalize_lower`/`normalize_upper` and
`transform_text` handle ASCII plus common Latin-1/Latin Extended-A, Greek,
and Cyrillic case mappings (including multi-character mappings such as
`ß -> SS` and `İ -> i̇`), preserving combining grapheme sequences and
leaving unmapped symbols/emoji untouched.

Theme names (max 128 graphemes) and font-family values (max 256 graphemes)
are restricted to safe label characters so untrusted inputs cannot inject CSS
braces/semicolons, markup, or ANSI escape sequences into `style_to_css` or
`to_css_variables`. Transparent/empty text colors serialize as `color:
transparent;` rather than an invalid empty CSS declaration. State lists are
bounded to 64 tokens of at most 128 graphemes each.

## Widget presets and states

- `button_style(theme, variant, state)` — `primary`, `secondary`, `ghost`,
  `danger`, `disabled`
- `text_style(theme, variant)` — `body`, `heading`, `muted`, `caption`,
  `code`, `link`
- `panel_style(theme)`, `card_style(theme)`, `input_style(theme, state)`
- `widget_style(theme, kind, variant, state)`
- `style_for_state(theme, base, state)`, `has_state(state, name)`

States support `hover`, `active`, `selected`, `focus`/`focus-visible`, and
`disabled`, either as a string or a list. State overlays preserve the base
style's layout, typography, and box properties.

## Render adapters

Framebuffer and WASM layouts accept `{x, y, width, height, text, padding,
padding_x, padding_y, border_width, border_color, border_style, radius,
background, color, font_size, text_align}`. Missing/invalid layouts fall back
to `160x40` at `(0, 0)`; coordinates clamp to `±1_000_000`, dimensions to
`0..4096`. Text is sanitized to one line and truncated by graphemes.

- `render_rbos_fb` / `fb_frame` return
  `{target: "rbos-fb", theme, mode, contrast, x, y, width, height, style, commands}`
  with `fill_rect` (background, clipped borders) and `draw_text` commands.
  Transparent/empty text colors (`transparent`, `none`, `""`, any case,
  including embedded format/control characters) omit `draw_text` in both
  framebuffer and WASM streams rather than emitting invalid color values.
- `render_wasm` / `wasm_frame` return the same frame with `target: "wasm"` and
  prepend `{op: "theme", name, mode, contrast}`; zero-sized frames emit no
  commands.
- `wasm_token_stream(theme)` emits one `token` command per design token.
- `to_css_variables(theme)` renders a deterministic `:root { --gt-* }` block.
- Zero/negative dimensions emit no draw commands and never loop unboundedly.

## Tests

`components/gui_theme/tests/gui_theme_test.rbl` covers built-in and malformed
themes, token aliases, color parsing/mixing, token resolution, inheritance
chains and immutability, widget states, UTF-8/grapheme text handling, TUI ANSI
output, framebuffer/WASM command streams and clipping, CSS variables, aliasing
isolation, numeric bounds, transparency, Unicode case mapping, exported
predicates, CSS/ANSI injection, Unicode separators/bidi controls, and
DoS-sized inputs.
