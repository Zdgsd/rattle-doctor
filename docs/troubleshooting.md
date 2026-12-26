# Troubleshooting

Real failures, mapped to their sources. Run `rattle-doctor` first — most of these show up as ✓/!/✗ rows before they bite.

## `carriage return (U+000D): use LF line endings`

AnTT refuses CRLF. Happens when `core.autocrlf=true` (Git for Windows' default) rewrites `.antt` files and `antt-project.json` on checkout — then *every* file fails, 41,131 of them.

- **Fix:** `git config core.autocrlf input`, then re-checkout the damaged files. Or apply [PR #40](https://github.com/anthropics/rattle/pull/40)'s two-line `.gitattributes` locally (`*.antt text eol=lf` + `antt-project.json text eol=lf`) until it merges.
- **Sources:** [issue #19](https://github.com/anthropics/rattle/issues/19), [PR #40](https://github.com/anthropics/rattle/pull/40) (open).
- On WSL2/ext4 with sane git config this never happens.

## Checkout fails on Windows: `invalid path 'con.rs'`, empty working tree

Git for Windows can't create `CON` (reserved device name) or files with `*` in the name. Three paths block the whole checkout ([issue #42](https://github.com/anthropics/rattle/issues/42)): `antt/crates/antt-refiner/src/con.rs`, `antt/mathlib/third_party/mathlib/src/Names/Con.antt`, `pushout_iso*.antt` (+ a symlink under `antt/port/cubical/overrides/`).

- **Fix A (zero-change):** clone on ext4 inside WSL2 — Windows name rules don't apply there.
- **Fix B (native Windows):** rename `con.rs` → `constructors.rs` keeping the module via `#[path = "constructors.rs"] mod con;`, and rename the `*` file.

## Symlinked files appear as plain text; `antt check` fails oddly inside `antt/lib`

`antt/lib` is built from symlinks into `third_party/`. Git for Windows checks symlinks out as text files unless `core.symlinks=true` is set (which needs Developer Mode on Windows).

- **Fix:** `git config core.symlinks true` + Developer Mode — or clone on ext4, where symlinks are native.

## `antt check` exits 3 — "a limit was met"

AnTT's step limit. Very large functions and crates can exceed it. Inside a Rattle crate the limit can't be raised — split the function. Standalone: raise it per the antt skill.

## Bootstrap looks hung

Read the last `Stage N` line from **this run** of [bootstrap.sh](https://github.com/anthropics/rattle/blob/3237c1496/rattle/bootstrap.sh). That stage started. It may still be running. All five stage directories exist before Stage 0.

- **Stage 0:** Cargo builds AnTT, then the script generates sources. If `env` couldn't find `cargo`, check `command -v cargo` in the launch shell ([first run](first-run.md)).
- **Stages 1–3:** the bootstrap compiler, full compiler and dev build, respectively.
- **Stages 4–5:** two optimized builds. After Stage 5 the script compares them before installing `build/rattle`. Look for `Stages 4 and 5 are equal` and a successful exit.

If you piped bootstrap into `tail`, run `echo "${PIPESTATUS[0]}"` in Bash **immediately** after the pipeline. Later commands overwrite that status.

A healthy run can be silent for an hour ([one WSL2 build](https://github.com/anthropics/rattle/issues/1736) took 4 h 14 min in all). For a background job, check `jobs -l` in the shell that started it. From the directory containing `bootstrap.sh`, compare `du -sh build/cargo build/stage*` a minute apart in another terminal. Stage 0 can grow `build/cargo` while every stage directory stays empty. Unchanged sizes alone don't prove a hang.

**Bazel says `missing input file '//:build/rattle'`?** The example needs the compiler. Check `ls -l build/rattle` in that same directory. If bootstrap never ran, start at [setup step 4](setup.md#4-bootstrap). If it's still running, let it finish. If it failed, look for the first error in that stage. A restart clears the stage directories.

## `File size limit exceeded` while checking contracts

One output (for example, `core.contracts`) can hit a per-file limit even with disk space to spare. A cached build may skip that write.

- **Filesystem:** run `df -h bazel-out/` in the workspace with the output symlink.
- **Single file:** run `ulimit -f` in the Bash shell that started the server. On Linux, use the PID from `bazel info server_pid` to read `Max file size` in [`/proc/PID/limits`](https://man7.org/linux/man-pages/man5/proc_pid_limits.5.html). If Bazel starts a new server, its limits tell you nothing about the old one. If the limit is too low, use a builder that allows larger files.

## Bootstrap crawls / swaps to death

- Under 32 GiB RAM → set `memory=` in `.wslconfig`, `wsl --shutdown`, retry.
- ARM64 (Snapdragon X) → x86_64-linux binaries run under qemu-user emulation. Check `ls /proc/sys/fs/binfmt_misc/` for `qemu-x86_64`. Expect slower builds; `rattle-doctor` warns about this.

## Bazel cache distrust / "a check does not defend against forged caches"

Don't share AnTT's or Bazel's cache with people or jobs you don't trust (README). For a verdict on someone else's text: `antt check --no-cache`, or `antt print --standalone FILE THEOREM`.

## "It's way too slow" ([issue #30](https://github.com/anthropics/rattle/issues/30))

The project's own answer so far is a smiley. The goals: 10x faster debug builds than Rust, <100 ms edit→binary in incremental mode, an O3 backend competitive with LLVM O3. It's a research preview — judge the demos (verified zlib at ~1.5x libdeflate, ray tracer), not the bootstrap.

## Where do I learn the language?

1. `rattle/docs/GUIDE.md` — ~5,000 tokens, read once
2. `skills/rattle` + `skills/antt` — the repo's Agent Skills; copy into your agent tool's skills folder
3. `antt/docs/primer*.md` — the proof assistant, primer by primer
