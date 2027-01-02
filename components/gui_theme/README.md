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
`high`. Explicit valid `contrast` metadata is preserved by `sanitize_theme` and
`override_theme` (invalid/missing values fall back to the mode default: `high`
for `high-contrast`, `normal` otherwise). Aliases such as `hc`, `auto`, `fg`,
`bg`, `muted`, `spacing.md`, and `border.radius.md`, `border-radius-md`, and
`font_size_lg` are normalized by token lookup; `auto_theme({system: ...})` also
accepts underscore/space variants such as `"HIGH CONTRAST"`.

Hex colors accept only `#rgba` or `#rrggbb` with zero/non-zero alpha rejected
strictly outside the explicit transparent zero-alpha forms (`#rgb0`/`#rrggbb00`
and CSS alpha-zero functions). Non-zero `#rgba`/`#rrggbbaa` colors are rejected
rather than truncated or expanded, so callers never receive an unintended
opaque fallback.

## Styles and inheritance

A resolved style record contains color, typography, layout, border, opacity,
and interaction fields. `default_style(theme)` returns all defaults.

- `resolve_style(theme, raw)` resolves tokens (`$name` or `token:name`),
  keywords, colors, metrics, and enums from defaults.
- `resolve_style_with_parent(theme, raw, parent)` and
  `inherit_style(theme, parent, raw)` apply inheritance rules: typography,
  color, text properties, and `cursor` inherit from the parent; layout/box
  properties reset to defaults unless set explicitly or marked `"inherit"`.
  Hand-built parent records are re-sanitized with the same bounds and
  allowlists as raw styles, so hostile parent colors, font families, enums,
  or numbers cannot propagate into resolved styles or downstream adapters.
- `compute_style(theme, chain)` resolves a bounded chain (max 64 layers) of
  parent-to-child raw styles.
- `merge_styles(theme, base, patch)` / `style_patch` resolve a patch against a
  base style using the same inheritance rules (inheritable fields carry from
  base unless overridden; box fields reset unless set or `"inherit"`).
- `style_get(style, prop)`, `style_is_inherited(prop)`, `style_to_css(theme, raw)`

`style_to_css` sanitizes the theme once per call, resolves every field against
an already-sanitized theme (`token_or` / `theme_tokens` do not rebuild or
re-sanitize token tables per reference), and serializes the resolved model with
strict allowlists/clamps: `color` (transparent fallback), optional
`background-color`, `border`, `outline`, and `border-radius` (positive/clipped
only), `padding`, `font-family`, `font-size`, `line-height`, `font-weight`,
optional `font-style`/`text-align`/`text-decoration`/`opacity` (non-default
only), and `letter-spacing`, `text-transform`, `margin` (`Y X` shorthand from
resolved `margin_y`/`margin_x`), `gap`, numeric `width`/`height` (`auto` is
omitted), `min-width`/`max-width` (`max-width` omitted at the unbounded
`max_extent_value()` sentinel), `display`, `position`, `overflow`, `z-index`,
and `cursor` (default values omitted to keep output compact).

All numeric fields clamp to safe bounds (`4096` spacing/extent, `512` font
size, `64` border width, `100000` z-index, etc.). `is_finite_number` accepts
all finite IEEE-754 values (including magnitudes above `1e308`), and invalid
`clamp_whole`/`clamp_float` fallbacks are sanitized to finite bounded values.
Invalid colors/enums keep their fallbacks. Input records are never mutated.

Text helpers are UTF-8/grapheme-aware and bounded to 4096 graphemes; oversized
inputs are pre-truncated before trimming or grapheme splitting so attackers
cannot force large intermediate allocations or quadratic string growth.
Grapheme cell-width classification uses a validated UTF-8 scalar decoder
(rejecting continuation/overlong/surrogate/out-of-range sequences deterministically)
without a 64-byte prefix cap, and Unicode width/zero-width tables generated from
pinned Unicode 16.0.0 East_Asian_Width and category data. A native Unicode
width-property primitive remains tracked in `docs/ledger/gui_theme.md`.
`safe_text` is display-safe by default: scalars, collection serialization
fast-path output, and structured serializer leaves/keys are all routed through
`sanitize_line`. It uses a cheap small-value fast path and a depth-limited
(max 3), size-capped serializer for oversized nested lists/records, so deep or
multi-megabyte structured inputs never materialize huge intermediate strings.
Record fields are resolved by key through `collections.field` against the
ordered `keys()` list rather than positionally pairing separate `keys()` /
`values()` traversals.

Control
characters (C0/C1 including ESC/BEL), Unicode line/paragraph separators
(U+2028/U+2029), bidi/zero-width format controls, and the complete Unicode
`Cf` / `Default_Ignorable_Code_Point` set (including astral Egyptian/shorthand
format controls, Arabic/Syriac format signs, full tag/variation-selector
planes, variation selectors, Hangul/Khmer/Mongolian fillers, combining
grapheme joiner, and reserved noncharacters) are stripped from single-line
output; CR/LF/TAB become spaces. ZWNJ/ZWJ/VS16 are preserved in general
single-line text for shaping and emoji clusters, but stripped from canonical
identifier fields (theme names and font families) to prevent invisible suffix
spoofing and cache-key collisions. `is_hex_body` accepts both lowercase and uppercase ASCII hex,
and rejects non-text, non-ASCII, newline/CR/control characters, Unicode
lookalikes, empty, and oversized inputs before the anchored hex check. Control-character
patterns are cached per module import
and matched in linear time with a clean-text fast path, and hex colors and
ASCII keywords bypass full Unicode normalization in `is_transparent` and
`sanitize_color`, and `starts_with` uses a grapheme-equivalent native fast path
for printable-ASCII prefixes, keeping repeated sanitization fast and bounded.
`normalize_lower`/`normalize_upper` and `transform_text` use full Unicode case
conversion (including multi-character mappings such as `ß -> SS` and
`İ -> i̇` across Latin, Greek, and Cyrillic), with context-independent sigma
(`Σ -> σ`) and titlecase digraph (`ǉ -> ǈ`, `ǌ -> ǋ`) rules, preserving
combining grapheme sequences and leaving symbols/emoji untouched.

Theme names (max 128 graphemes) and font-family values (max 256 graphemes)
are restricted to safe label characters so untrusted inputs cannot inject CSS
braces/semicolons, markup, or ANSI escape sequences into `style_to_css` or
`to_css_variables`. Transparent/empty text colors serialize as `color:
transparent;` rather than an invalid empty CSS declaration. CSS custom property
names are restricted to a strict ASCII `[a-z0-9_-]` allowlist (prefixed with
`--gt-`, with runs of `-` collapsed and leading `-` dropped) and values strip
CSS syntax punctuation, so neither can break out of a `:root` declaration.
State lists are bounded to 64 tokens of at most 128 graphemes each.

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

- Focus/focus-visible styles render a visible focus ring consistently:
  `style_to_css` emits `outline`, framebuffer/WASM `box_commands` emit inset
  outline `fill_rect` edges, and TUI emits a colored-underline SGR indicator.
- `render_rbos_fb` / `fb_frame` return
  `{target: "rbos-fb", theme, mode, contrast, x, y, width, height, style, commands}`
  with `fill_rect` (background, clipped borders, focus outline) and `draw_text` commands.
  Clean transparent/alpha-zero text colors (`transparent`, `none`, any case,
  plus CSS alpha-zero forms such as `#0000`, `#00000000`, `rgba(0,0,0,0)`,
  `rgb(0 0 0 / 0%)`, and `hsla(..., 0)`) omit `draw_text` in both framebuffer
  and WASM streams. Inputs obfuscated with control/format characters are
  rejected fail-visible rather than being stripped into a transparency alias.
  Non-solid border styles (`dashed`, `dotted`, `double`) emit deterministic,
  bounded patterned `fill_rect` commands distinct from `solid`; `none` omits
  border commands.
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
