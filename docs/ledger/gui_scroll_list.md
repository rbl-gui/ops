# gui_scroll_list upstream findings

| ID | Status | Target Component | Summary | Reproduction Snippet | Upstream Link |
|---|---|---|---|---|---|
| gui-018-record-field-count | `[BLOCKED_BY_CORE]` | gui_scroll_list | The Redblue runtime exposes no raw record field count (e.g. `record.field_count`), and `keys(record)` materializes the full key list before any cap can be enforced. Record-to-text coercion is therefore quarantined (returns `""`) until an atomic field-count/size-bound primitive exists; list coercion remains bounded. | `let r = collections.namedtuple(names, vals); let ks = keys(r);` | Redblue v0.49.1 (`rb`) runtime |
