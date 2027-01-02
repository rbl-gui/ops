# Out-of-Scope Findings & Upstream Core Blockers Ledger

Entries logged here follow `AGENTS.md` Section "Out-of-Scope Findings & Defect Protocol"
and `docs/FUTURE_ROADMAP_AND_DEFERRED.md` Section 31.1 (`[BLOCKED_BY_CORE]` / `[COMPILER_REGRESSION]`).

| ID | Status | Target Component | Summary | Reproduction Snippet | Upstream Link |
|---|---|---|---|---|---|
| gui-018-record-field-count | `[BLOCKED_BY_CORE]` | gui_scroll_list | No runtime record field-count primitive without materializing `keys(record)`; bounded record rejection cannot avoid key-list allocation upstream. | `let r = collections.namedtuple(names, vals); keys(r)` | See `docs/ledger/gui_scroll_list.md` |
