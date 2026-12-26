# gui_canvas2d upstream findings

| ID | Status | Target Component | Summary | Reproduction Snippet | Upstream Link |
|---|---|---|---|---|---|
| gui_canvas2d-csprng | `[BLOCKED_BY_CORE]` | gui_canvas2d | Default capability keys and random key-id salts rely on `uuid.generate()` being backed by an operating-system CSPRNG (`getrandom(2)`/`/dev/urandom`). The component cannot inspect or enforce the runtime implementation from pure Redblue; `rb` must guarantee that `uuid.generate()` never falls back to a predictable PRNG. | `let key = "bytes:" + hash.sha256(uuid.generate() + "|" + uuid.generate() + "|" + uuid.generate() + "|" + uuid.generate())` | Redblue v0.49.1 (`rb`) runtime |
