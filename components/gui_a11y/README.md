# gui_a11y

Pure-Redblue accessibility tree, ARIA role/state validation, and keyboard-only
audit component (`gui-024`).

The component accepts flat node descriptions and builds a sanitized, immutable
accessibility tree. It validates ARIA roles and state tokens, reports structural
and accessible-name issues, models sequential keyboard focus and keyboard
activation, and renders the tree to TUI text, an `rbos-fb` framebuffer command
stream, or a deterministic WASM command stream.

## Targets

- **tui** — indented text tree with focus marker, role, accessible name, and
  state tags; display-cell-aware truncation and padding (`tui_lines`, `render_tui`).
- **rbos-fb** — framebuffer command stream (`render_rbos_fb`, `fb_frame`).
- **wasm** — the same command stream with target `"wasm"` (`render_wasm`,
  `wasm_frame`).

## Node input model

Nodes are plain records. Missing or malformed fields are normalized; inputs are
never mutated.

| Field | Meaning |
|---|---|
| `id` | unique node id (generated if missing) |
| `role` | ARIA role (case-insensitive, validated) |
| `name`, `aria_label`, `label` | accessible name fallbacks |
| `description`, `value`, `text` | description, value, and text fallback for name |
| `parent`, `children` | parent id and ordered child id list |
| `labelledby`, `describedby`, `controls` | id reference strings or lists |
| `bounds` | `{x, y, width, height}`; negative sizes clamp to 0 |
| `focusable`, `on_click`, `on_key`, `focus_visible` | keyboard/focus metadata |
| `hidden`, `disabled`, `checked`, `expanded`, `selected`, `pressed`, `invalid`, `live`, `modal`, `readonly`, `required`, `busy`, `grabbed`, `haspopup`, `orientation`, `current`, `autocomplete`, `sort`, `dropeffect` | ARIA state tokens |
| `valuemin`, `valuemax`, `valuenow`, `level`, `tabindex` | numeric states |

State normalization rules:

- boolean states accept `yes`/`no` and `"true"`/`"false"`;
- `checked` and `pressed` accept `"true"`, `"false"`, `"mixed"` (and `yes`/`no`);
- enumerated tokens are lowercased and validated (`invalid`, `live`,
  `haspopup`, `orientation`, `current`, `autocomplete`, `sort`, `dropeffect`);
- `level` must be an integer in `1..100`; heading audit further requires `1..6`;
- `tabindex` clamps to `-1..32767`;
- `valuenow` is checked against `valuemin`/`valuemax` when present.

Structural limits: max 1024 nodes, depth 64, 512 rendered rows, 4096 issues,
4096 text columns, coordinates and frame sizes bounded. Cycles, duplicate ids,
missing parents/children, multiple parents, and excessive depth are broken
deterministically and reported as issues. Untrusted tree-shaped records are
schema- and field-validated and rebuilt through `build_tree` when malformed;
issue-list overflow inserts a fatal `issue_limit_exceeded` error so truncated
audits cannot report a false pass.

Control sequences, C1/C0 controls, DEL, bidi overrides, zero-width formatting
characters, and Unicode line separators are stripped or neutralized from
rendered text. Layout colors accept only bounded `#rgb` or `#rrggbb` hex values
and fall back to safe defaults for anything else. Names are trimmed and
canonicalized; whitespace-only or zero-width-only names fall back to
`aria_label`/`label` and are treated as missing for audit purposes. IDs must be
canonical bounded tokens with visible content and without whitespace; invisible
variation-selector or combining-mark-only tokens are rejected as invalid IDs.

## Roles

`validate_role` reports `valid`, `known`, `abstract`, `category`,
`focusable`, `requires_name`, and `required_states`. Abstract ARIA roles
(`widget`, `landmark`, `command`, ...) are rejected for direct use.

Required states enforced for common roles include:

- `checkbox`, `radio`, `switch`, `menuitemcheckbox`, `menuitemradio` -> `checked`
- `option`, `tab` -> `selected`
- `combobox` -> `expanded`
- `heading` -> `level`
- `slider`, `spinbutton`, `scrollbar` -> `valuenow`

## Tree API

- `build_tree(nodes)` -> `{schema, nodes, roots, issues, valid}`
- `find_node`, `child_nodes`, `root_ids`, `preorder`
- `path_to`, `ancestors`, `descendants`, `depth_of`, `subtree_size`
- `is_visible`, `is_disabled` (effective through ancestors)
- `accessible_name`, `accessible_description` — chained `labelledby` and
  visible child/name-from-content fallbacks with cycle and depth protection
- `normalize_node`, `validate_node`
- `validate_states`, `normalize_states`, `empty_states`
- `sanitize_rect`, `split_ids`

## Audit API

- `audit_tree(tree_or_nodes)` -> `{passed, issue_count, error_count,
  warning_count, issues, node_count}`
  - role validity, required accessible names, required states, heading levels,
    dangling id references, invalid child roles, multiple `main` landmarks,
    heading level jumps
- `audit_keyboard(tree_or_nodes)` -> `{passed, issue_count, error_count,
  warning_count, issues, tab_order, focusable_count, tabbable_count}`
  - positive `tabindex`, hidden focusable nodes, click handlers without
    keyboard handlers, unreachable interactive nodes, missing focus indicators,
    no tabbable interactive path
- `audit_all(tree_or_nodes)` combines both audits with nested `tree` and
  `keyboard` reports.

Issues are records: `{code, severity, node_id, field, message}` with severity
`"error"` or `"warning"`. `passed` is true only when there are no errors. If an
audit exceeds the issue cap the final slot becomes an
`issue_limit_exceeded` error, so `passed` is never true for a truncated audit;
untrusted tree records that supply that audit-owned marker are rejected and
rebuilt.

## Keyboard focus API

- `tab_order(tree)` — positive `tabindex` ascending (stable, document order),
  followed by natural-order tabbable nodes; hidden, disabled, non-focusable,
  and `tabindex < 0` nodes are excluded.
- `tab_next(tree, current_id, backwards)` — wraps through the tab order and
  returns `nothing` when nothing is tabbable.
- `handle_key(tree, current_id, key)` — handles `Tab`, `Shift+Tab`,
  arrows, `Home`/`End`, `Enter`/`Space`, and `Escape`, returning
  `{handled, focused_id, activated_id, action, key}`. Inside composites,
  arrows/`Home`/`End` perform roving focus over managed items, Tab uses the
  composite tab stop, and `Enter`/`Space` activate the focused current item.
- `composite_items(tree, composite_id)`, `composite_active(tree, composite_id)`
  — expose roving managed items and the active/selected item.

Composite-managed items (`option`, `treeitem`, `tab`, `radio`, `menuitem*`,
`gridcell`) with `tabindex: -1` inside a composite ancestor are not flagged as
unreachable and are reachable through the roving key model above.

## Render API

- `sanitize_layout(layout)` — default width 640, padding 1, row height 1,
  `max_rows` 512, colors, and bounded coordinates.
- `node_line(tree, node, width)`, `tui_lines(tree, width)`,
  `render_tui(tree, width)`
- `render_rbos_fb(nodes, layout)`, `render_wasm(nodes, layout)`,
  `fb_frame`, `wasm_frame`

Frames return:

```
{target, width, height, node_count, visible_count, commands}
```

Commands use `fill_rect`, `push_clip`, `draw_text`, and `pop_clip`. Zero or
negative widths return zeroed geometry with `visible_count: 0` and no commands;
non-positive heights omit commands and visible rows. An inner width of zero or
less emits only the frame/clip shell with `visible_count: 0`. Rows are clipped
to the layout height and `max_rows`; text is display-cell-width truncated and
padded to the inner width using wide/combining/ZWJ-aware cell widths.
