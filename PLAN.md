# Rattle WSL — Research & Plan
_Drafted Dec 18, 2026 (UTC). All claims below verified live unless marked._

**Decisions (Dec 18):** repo = [`github.com/Zdgsd/rattle-doctor`](https://github.com/Zdgsd/rattle-doctor) — tool name doubles as project name. Auth = `gh` device flow as **Zdgsd** (scopes: repo, read:org, workflow; auto-refreshing). Phase 0 GitHub leg done: comments on [#42](https://github.com/anthropics/rattle/issues/42#issuecomment-7855629747) and [#19](https://github.com/anthropics/rattle/issues/19#issuecomment-7855630060), +1 on PR #40.

## 1. The wave (verified)

| Signal | State |
|---|---|
| Repo | `anthropics/rattle`, created **Dec 17, 2026**, Apache-2.0 |
| Stars | 5.3k (morning snapshot) → 6.6k → **6.9k same day**; 319 forks; 42 open issues |
| Hacker News | front page: **486 pts, 329 comments** ("Anthropic's Rattle Language") |
| Reddit | r/accelerate (16 comments), r/rust (48 comments, 62 upvotes), r/rust second thread |
| Coverage | runtimewire.com, aifrontierpost.com, explainx.ai, DeepWiki, HotRepo |
| Discussions tab | **off** — the community triages in issues |
| CI | none in-repo |

What Rattle actually is (from README): a Rust-like, dependently-typed language.
`rattle/` = compiler (Bazel 9.3.1 monorepo, 6-stage bootstrap, 4–6 h on 12 cores / 32 GiB),
`antt/` = cubical type-theory proof assistant written in **Rust** (Cargo),
`x86-model/` = formal x86+Linux model in **Lean** and AnTT. Demos: verified zlib (1.5× faster than libdeflate), ray tracer, compiler; AnTT holds Mathlib's 230k theorems and a GRH proof.

README stance: *research preview, not maintained, not accepting contributions, not for production.*
→ The opening is exactly the user's brief: **be the people who make it easier to use.**

### Active community helpers (relationship targets)
- **404khai** — PR #40 (`.gitattributes` LF fix, open, gated by `claude-approvals[bot]` needing 2 human approvals), PR #41 (antt help exit code), PR #39 (floats char/string ext).
- **vincentkoc** — 5 open PRs, mostly antt/expansion bug fixes (#17, #21, #22, #23).
- **eugenebokhan** — PR #3: arm64 Mach-O for macOS/iOS (the other "port" wave).
- **Issue #44** — `rattle.wiki` unofficial community doc site, under construction.

### The two Windows-side blockers (our thesis)
- **Issue #19**: Git for Windows default `core.autocrlf=true` writes CRLF; AnTT parser dies on every `.antt` file (`carriage return (U+000D): use LF line endings`). PR #40 pins `*.antt` + `antt-project.json` to LF — **open, don't duplicate**.
- **Issue #42**: checkout fails outright on Windows — `con.rs` / `Con.antt` (reserved device name `CON`) and `pushout_iso*.antt` (`*` illegal in Windows filenames), plus a symlink under `antt/port/cubical/overrides/`.

**Key insight:** all three blockers vanish when you clone on **ext4 inside WSL2**. The doctor's most important check is *where the checkout lives* (/mnt/c = 9p = slow + Windows name rules; ~/ on ext4 = fast + clean).

## 2. Project: Rattle WSL
Unofficial Windows/WSL2 companion. Not a port, not official. Onboarding + diagnostics layer.
No GUI in v0 — a working doctor script, reliable instructions, one honest demo.

### rattle-doctor v0 — check matrix (every row sourced from the repo)
| # | Check | Source of truth |
|---|---|---|
| 1 | WSL2 present (`/proc/version` contains microsoft); WSL version | baseline |
| 2 | Arch = x86_64; ARM64 → warn (qemu-user emulation, slower bootstrap) | README "x86-64 Linux" |
| 3 | Bash ≥ 4.4 | bootstrap.sh |
| 4 | GNU coreutils ≥ 8.31 | README |
| 5 | rustup present + `x86_64-unknown-linux-musl` target installed | README build section |
| 6 | Bazel 9.3.1 (matches `.bazelversion`; prefer bazelisk) | rattle/.bazelversion |
| 7 | Lean toolchain for `x86-model` (optional path) | lakefile.lean |
| 8 | Disk ≥ 100 GB free (tests), warn < 32 GiB RAM | README Testing |
| 9 | Checkout on ext4, not /mnt/c (9p slowness + name rules) | issue #42 |
| 10 | `core.autocrlf` / `core.symlinks` config; scan working tree for CRLF-damaged `.antt` files | issue #19, PR #40 |
| 11 | Reserved names (`CON`), `*` in paths, dangling symlinks in tree | issue #42 |
| 12 | First-run smoke: minimal AnTT check on a fixture (`antt check --allow-holes`) | antt skill loop |

Output: `pass/warn/fail` per line with the exact fix command. **Inspect, don't mutate** global git settings (per brief).

### Deliverables
1. `rattle-doctor` — POSIX-ish bash, zero deps beyond coreutils, runs anywhere WSL2 or native Linux.
2. Setup guide — reproducible: `wsl --install` → deps (rustup, bazelisk, lean) → clone **on ext4** → `./bootstrap.sh` (4–6 h; fast path `bootstrap.sh build/rattle` ≈ 45 min) → `bazel test`.
3. First-run test — walk `exprc`/`chunks` example + one minimal AnTT file check; transcript, not prose.
4. Troubleshooting — mapped to real issues: #19 CRLF, #42 reserved names/symlinks, #30 "too slow", 9p slowness, ARM64 emulation, cache distrust (`--no-cache`).
5. Demo — terminal recording (asciinema or GIF) of doctor + first example on a real WSL2 box.

## 3. Installed / to install

**Done this session:**
- ✓ Repo skills → `~/.hermes/skills/software-development/rattle` and `.../antt`
  (README: "give it the two skills. They follow the Agent Skills format" — these teach me the Bazel proof-loop and AnTT tactics; they are how I write `.rt`/`.antt` correctly.)
- ✓ `gh` CLI 2.108.0 → `~/.local/bin/gh` (apt's 2.4.0 was too old for issues/PR porcelain)
- ✓ Shallow clone for reference → `~/rattle-src` (59,151 files)

**Agents:**
- `delegate_task` subagents for: parallel WSL2 quirk research, doc drafting, dogfood QA of the doctor script, code review before publish.
- `browser_exec` for Reddit/HN pages that block plain fetch.

**Plugins:** existing (google, mobile-app-connector, qqbot, weixin) cover chat; `gh` covers GitHub. No new MCP server needed for v0 — revisit DeepWiki MCP if repo Q&A depth becomes the bottleneck.

## 4. Creds plan (what your credentials do)

| Cred | Mechanism | Used for |
|---|---|---|
| **GitHub PAT** (fine-grained: contents+issues+pull-requests RW) or OAuth device flow | `gh auth login` → `~/.config/gh/hosts.yml` (chmod 600) | comment on rattle issues (#42 WSL2 angle, endorse PR #40), open/track our repo's issues & PRs, watch `gh pr checks` on upstream, triage labels |
| GitHub username | — | hosting `github.com/<you>/rattle-wsl` |
| X (optional) | `xurl` skill | wave posts while HN thread is hot |
| Reddit (optional) | browser session | follow-up posts in r/rust / r/accelerate |

## 5. Phases

- **Phase 0 — ride the wave:** ✓ done Dec 18 — #42 comment (ext4/WSL2 escape hatch), #19 comment (+1 PR #40, minimal-pin argument, symlink trap), 👍 on PR #40. Social posting (X/Reddit) still undecided.
- **Phase 1 — doctor v0:** write `rattle-doctor`, test here (Ubuntu 22.04 ≈ WSL2 shape), self-check against `~/rattle-src`, README.
- **Phase 2 — guide + first run:** setup guide, first-run transcript, troubleshooting page. Verify WSL2 bazel quirks empirically on a real Windows box when possible.
- **Phase 3 — demo + publish:** terminal demo, publish repo, link from HN thread / Reddit / X, daily star+issue watch.
- **Ongoing:** answer Windows questions in rattle issues, keep docs synced with `main`, watch PR #40 merge (then doctor's CRLF check flips from warn to verify).

## 6. Risks / notes
- Upstream takes **no contributions** — our value is the companion layer; upstream PRs (#19/#42 fixes) are still welcome and visible.
- PR #40 is gated by `claude-approvals[bot]` (2 human approvals) — it may sit open a while; doctor must handle both states.
- Bootstrap honesty: 4–6 h + 100 GB is the headline; the demo should show the *fast path* too.
- No upstream CI → our demo transcript is the proof it works.
- `sudo -n` required a password this session (memory says NOPASSWD) — recheck sudoers if installs need it; `~/.local/bin` works without sudo.
