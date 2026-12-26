# gui_animation

Pure-Redblue animation component (`gui-023`): tweening, cubic-bezier curves,
spring physics, keyframe timelines, and deterministic TUI / `rbos` framebuffer
/ WASM command-stream renderers.

## Targets

- **tui** — control/bidi-sanitized, display-cell-width text bars and track rows
  via `tui_stage_rows` and `render_tui`.
- **rbos-fb** — framebuffer command streams via `render_rbos_fb`.
- **wasm** — the same deterministic command stream with target `"wasm"` via
  `render_wasm`.

No native windowing, GPU, or runtime primitive is required. Every command is a
plain record (`fill_rect`, `push_clip`, `pop_clip`, `draw_text`) emitted into a
list; renderers never touch host state.

## Numeric model

All public entry points sanitize their inputs:

- Non-numeric, `nothing`, NaN, and non-finite values fall back to safe defaults.
- Durations are clamped to `0 .. 1_000_000_000`.
- Positions, values, and control points are bounded before multiplication so
  overflow and unbounded loops are impossible.
- State records and frames are immutable values: updates return fresh records
  and never mutate caller lists or records.

Helpers: `finite_or`, `clamp_real`, `clamp_int`, `clamp01`, `lerp`,
`inverse_lerp`, `map_range`.

## Easing and cubic-bezier

- `ease(name, progress)` supports `linear`, `smoothstep`, `smootherstep`,
  `ease`, `ease_in`, `ease_out`, `ease_in_out`, quad/cubic/quart/quint
  `ease_(in|out|in_out)_*`, sine, expo, circ, back, bounce, and elastic
  families. Unknown names fall back to linear. Endpoints are exact `0` and `1`.
- `ease_in_bounce`, `ease_out_bounce`, `ease_in_elastic`, `ease_out_elastic`.
- `cubic_bezier(progress, x1, y1, x2, y2)` solves x for progress with a fixed
  40-step bisection (no Newton instability) and returns the curve y.
- `new_bezier(x1, y1, x2, y2)`, `sample_bezier(curve, progress)`,
  `bezier_preset(name)` for `ease`, `ease_in`, `ease_out`, `ease_in_out`, and
  cubic CSS presets.

## Tweening

- `new_tween(start, finish, duration)` -> `{start, finish, duration, delay, easing}`
- `with_tween_easing`, `with_tween_delay`, `with_tween_duration`,
  `reverse_tween`
- `sample_tween(tween, elapsed)` ->
  `{value, raw, eased, done, waiting, active, elapsed, duration, delay, easing}`
- `tween_at(tween, elapsed)`, `tween_between(start, finish, progress, easing)`

Zero-duration tweens complete as soon as their delay has elapsed.

## Spring physics

Damped harmonic oscillator solved analytically for all three damping regimes
(under-damped, critically damped, over-damped):

- `new_spring(start, finish, stiffness, damping, mass)` (defaults `170`, `26`, `1`)
- `with_spring_velocity(spring, initial_velocity)`
- `spring_at(spring, elapsed)` ->
  `{value, velocity, progress, settled, elapsed}`
- `spring_value`, `spring_progress`, `spring_settled`
- `spring_step(spring, position, velocity, dt)` advances one frame analytically
  and returns `{value, velocity, target, settled}` (dt clamped to `0 .. 10`).

`settled` uses a scale-aware tolerance, so springs with large ranges settle
too. Results are bounded to avoid overflow from extreme input values.

## Keyframe timeline

- `new_keyframe(time, value, easing)` / `normalize_keyframe`
- `new_timeline(keyframes, duration)` sorts keyframes by time, clamps times
  into `0 .. duration`, clamps values, and caps lists at 512 keyframes.
  A duration of `0` (or invalid/negative) derives the duration from the latest
  keyframe time.
- `with_timeline_loop`, `with_timeline_duration`
- `sample_timeline(timeline, elapsed)` ->
  `{value, raw, eased, time, duration, done, cycle, segment,
  segment_progress, looping}`
- `timeline_value`, `timeline_done`, `timeline_keyframe_count`

A segment's easing belongs to its starting keyframe. Before the first keyframe
the first value is held; after the last keyframe the last value is held.
Duplicate timestamps are handled without zero-length division.

## Stages and rendering

Tracks:

- `new_tween_track(label, tween)`
- `new_spring_track(label, spring)`
- `new_timeline_track(label, timeline)`
- `with_track_range(track, min, max)`, `with_track_color(track, color)`
- `sample_track(track, elapsed)` ->
  `{kind, label, value, progress, visual, done, min, max, color}`

Stages:

- `new_stage(tracks)` (caps tracks at 256)
- `with_stage_background`, `with_stage_track_color`, `with_stage_text_color`
- `stage_duration(stage)`
- `sample_stage(stage, elapsed)` -> `{elapsed, done, tracks}`

TUI:

- `tui_bar(visual, width)` renders `#`/`-` bars.
- `tui_bar_row(label, visual, width)` renders fixed-width grapheme-safe rows.
- `tui_stage_rows(stage, elapsed, width)`, `render_tui(stage, elapsed, width)`.
- Width `< 10` renders the label only; zero/negative width yields empty cells.
- Text helpers: `safe_text`, `sanitize_line`, `spaces`, `text_width`,
  `truncate_text`, `fit_text`, `left_pad`. Labels are capped before Unicode
  segmentation, strip C0/C1/DEL, bidi, and format controls, and are laid out by
  wcwidth-style display columns (wide CJK/emoji = 2, combining/ZWJ chains = cluster width).
  Raw input is length-capped before grapheme segmentation, padding/bar builders
  are linear-time chunked repeats, and truncation never splits a grapheme cluster
  (combining, ZWJ, keycap, or flag sequences stay intact). Non-text values that
  are lists/records coerce to `""` instead of stringifying arbitrary data.
- Colors accept only `#RGB`, `#RGBA`, `#RRGGBB`, or `#RRGGBBAA`; all other text
  falls back to the safe default.
- Tween delay + duration is bounded to `1_000_000_000`, and positive durations are
  floored at `min_duration_value()` (`0.001`) so looping timelines stay finite.
- Easing and preset names are capped before comparison; already-normalized
  timelines carry a validated fast-path marker and binary-search segment lookup
  so repeated stage sampling never re-sorts or linearly rescans keyframes.

Framebuffer / WASM:

- `sanitize_layout(layout)` yields
  `{x, y, width, height, auto_height, padding, gap, track_height,
  label_width, background, track_color, text_color}`.
  Defaults: `width = 320`, auto height, `padding = 8`, `gap = 4`,
  `track_height = 14`, `label_width = 96`.
- `render_rbos_fb(stage, elapsed, layout)` and
  `render_wasm(stage, elapsed, layout)` return:
  `{target, width, height, elapsed, duration, done, track_count, tracks, commands}`.

Command stream:

1. `fill_rect` background for the full frame.
2. `push_clip` for the frame bounds.
3. For each visible track row that fits inside the frame clip:
   optional `draw_text` label, `fill_rect` track, and `fill_rect` progress fill
   (omitted when the fill width rounds to zero).
4. `pop_clip`.

Zero or negative frame dimensions emit no commands. Explicitly non-positive
`height` means zero height (no commands); omitting `height` auto-sizes from the
track list. Colors fall back to stage colors when absent or invalid in layout.
