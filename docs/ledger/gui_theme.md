# gui_theme upstream findings

| ID | Status | Target Component | Summary | Reproduction Snippet | Upstream Link |
|---|---|---|---|---|---|
| gui-005-unicode-width-primitive | `[BLOCKED_BY_CORE]` | gui_theme | The runtime exposes grapheme segmentation (`text.graphemes`) but no native Unicode `East_Asian_Width` / `Grapheme_Cluster_Break` / `Extended_Pictographic` width primitive. `gui_theme` therefore ships generated tables pinned to Unicode 16.0.0 (validated by adversarial width tests) and a validated bounded UTF-8 scalar walk; replacing them with core width APIs requires an upstream runtime primitive. | `gt.text_width("©\ufe0f")`, `gt.text_width(bytes.text([240, 159, 171, 184]))` | Redblue v0.59.4 (`rb`) runtime |
