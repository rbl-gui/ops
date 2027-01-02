# gui_flex_layout upstream findings

| ID | Status | Target Component | Summary | Reproduction Snippet | Upstream Link |
|---|---|---|---|---|---|
| gui-018-record-field-count | `[BLOCKED_BY_CORE]` | gui_flex_layout | Record-to-text coercion cannot be size-bounded from pure Redblue: there is no atomic `record.field_count`, and `keys(record)` materializes every key before any cap can be enforced. `coerce_text` quarantines records (returns `""`) and only coerces lists whose element count and cumulative scalar size stay within `max_text_length()`. | `let r = collections.namedtuple(names, vals); let ks = keys(r);` | Redblue v0.49.3 (`rb`) runtime |
| gui-018-baseline-metrics | `[BLOCKED_BY_CORE]` | gui_flex_layout | Baseline alignment (`baseline` / `first-baseline` / `last-baseline`) requires native font/text baseline metrics that are unavailable in pure `.rbl` flexbox without text measurement; `normalize_align` deterministically maps these aliases to `start` until core exposes baseline offsets. | `import gui_flex_layout as fl; fl.normalize_align("baseline")` | Redblue runtime |
