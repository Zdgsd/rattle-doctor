# First run

A minimal walk: check one AnTT file, then run one Rattle example. The transcript below comes from a real WSL2 box — this stub documents the shape until then.

## 0. Prerequisites

`rattle-doctor ~/rattle` with no ✗ rows.

## 1. Build the AnTT checker (minutes)

```sh
cd ~/rattle/antt
cargo build --release -p antt
```

## 2. Check one file

```sh
./target/release/antt check --allow-holes docs/primer/src/Toy.antt
```

Read the context after `⊢` — that's your open goal. Fill it from the outside in, leaving named holes `{! e !}` to try terms at a goal. Finish with `antt check src` (exit 0 = no holes, no errors).

## 3. Run a Rattle example

```sh
cd ~/rattle/rattle
bazel run //examples:exprc.dev
```

The `.dev` target prints each open goal with the facts it may use. Never guess a name — copy it from the output.

## Transcript — rig #2, Dec 18 2026

Machine: fresh `ubuntu:22.04` docker container on a Crusoe sandbox (AS26356), 144G RAM, 11G disk, overlay fs, x86_64 native. **Not WSL2** — the WSL2 kernel-detection row is unit-tested against a real WSL2 kernel string; everything else ran for real. Full log: `rig-log.txt`.

1. **Doctor on the bare box**: 4 ok, 1 warn, 3 fail — rustup, bazel, disk missing, exactly as expected. (Verbatim in the README.)
2. **Toolchain install**: rustup 1.29.4 + `x86_64-unknown-linux-musl` target; bazelisk. Doctor re-run: the rows flipped ✓. Note: bazelisk with no repo present fetches the latest bazel (9.4.0); once `.bazelversion` exists it honours the pin (9.3.1) — verified in step 8.
3. **Clone**: 1,007 MB at `3237c1496 Initial release`. Repo-mode doctor: 8 ok, 2 warn — lean (optional) and issue #42's three paths, correctly flagged "fine on ext4/WSL2".
4. **Build AnTT**: `cargo build --release -p antt` → **11 min 22 s** wall.
5. **First check**: `antt check --allow-holes src/Toy.antt` (from `antt/docs/primer`) → **28 declarations admitted, 0 rejected, 0 with holes, exit 0**; 7 imported modules whole from cache.
6. **First example**: `bazel build //examples/exprc/cli` → **failed in 12 s, correctly**: `genrule //:bootstrapped failed: missing input file '//:build/rattle'`. The examples depend on the bootstrapped compiler; run `./bootstrap.sh` first (AGENTS.md says to check for `build/rattle` before starting). Bootstrap is now running on the rig; its timing lands with it.
7. **Bootstrap**: launch #1 died at Stage 0 in 0.012 s — `env: 'cargo': No such file or directory`. Cause: the rig command forgot to source `~/.cargo/env`, so `build_antt`'s `env -C ../antt cargo build` found no cargo. A rig-script bug, not a repo one; relaunched with the env sourced and the exit code captured before the pipe (the first run's `bootstrap-exit=0` was `tail`'s status, not bootstrap's). The rig had 4.4 GB free against a README that wants 100 — if it dies on disk, that death is itself a transcript finding.

Caveats stated plainly: overlay fs (not ext4), `--net=host` (bridge DNS artifact of this sandbox), native x86_64 (the ARM64/qemu row never exercised). A real WSL2 box remains the missing transcript.

## Dogfood results (Phase B, Dec 18 2026)

- **/mnt path check**: verified in a container — a checkout under `/mnt/fake` fires the 9p warning ("move the checkout to ext4"). On WSL2, `/mnt/c` is the real 9p.
- **ARM64 row**: analyst-verified only. This sandbox's binfmt_misc has no qemu-aarch64 entry, so an arm64 container cannot exec here; the macOS CI runner (arm64) exercises the arch row on every push instead.
- **Memory row**: WSL2-native behavior. Docker's `/proc/meminfo` shows host RAM regardless of cgroup limits, so the < 32 GiB warning cannot fire inside a container; on WSL2 the kernel honors `.wslconfig` and the row fires there.
