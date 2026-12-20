# rattle-doctor

![doctor](https://github.com/Zdgsd/rattle-doctor/actions/workflows/doctor.yml/badge.svg) [![CI](https://github.com/Zdgsd/rattle-doctor/actions/workflows/ci.yml/badge.svg)](https://github.com/Zdgsd/rattle-doctor/actions/workflows/ci.yml)

**Can your machine run [Anthropic's Rattle](https://github.com/anthropics/rattle)?** Find out before a six-hour bootstrap tells you.

One bash script. No dependencies beyond coreutils. Inspects only — every finding comes with the exact command that fixes it, and nothing is ever written to your git config.

```console
$ rattle-doctor
rattle-doctor v0.1.0 — Rattle readiness check
  · environment: native Linux
  ✓ architecture: x86_64 (Rattle's target)
  ✓ bash: 5.1.16 (bootstrap.sh needs >= 4.4)
  ✓ coreutils: 8.32 (>= 8.31)
  ✗ rustup: not found
    → curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
  ✗ bazel: not found (repo pins 9.3.1 via .bazelversion)
    → install bazelisk (npm i -g @bazel/bazelisk / go install github.com/bazelbuild/bazelisk) or bazel 9.3.1
  ✗ disk: 11G free — too little for bootstrap + tests
    → free space (>= 100G recommended)
  ✓ memory: 144G (README benchmarks use 32 GiB)

summary
  4 ok, 1 warn, 3 fail
```

## Why this exists

Rattle targets x86-64 Linux. WSL2 *is* x86-64 Linux — the shortest path for Windows users — but the Windows↔WSL2 boundary has real traps:

| Trap | Where it bites |
|---|---|
| CRLF line endings (`core.autocrlf=true`) | every `.antt` check dies on `carriage return (U+000D)` — [issue #19](https://github.com/anthropics/rattle/issues/19), fix pending in [PR #40](https://github.com/anthropics/rattle/pull/40) |
| Reserved names + `*` in filenames | Git-for-Windows checkout fails outright ([issue #42](https://github.com/anthropics/rattle/issues/42)): `con.rs`, `Con.antt`, `pushout_iso*.antt` |
| Symlinks | `antt/lib` → `third_party/` checks out as plain text files without `core.symlinks=true` |
| `/mnt/c` (9p) | git and bazel crawl; Windows name rules leak into the checkout |
| The six-hour bootstrap | wants 32 GiB RAM and ~100 GB disk; most boxes have neither |

**Clone on ext4 inside WSL2 and most of these dissolve.** The doctor's first job is telling you whether your checkout is in the right place.

## Usage

```console
$ rattle-doctor              # environment checks only
$ rattle-doctor ~/rattle     # + repo checks: checkout location, CRLF damage,
                             #   reserved names, dangling symlinks, toolchain,
                             #   first-run smoke test of the AnTT checker
```

Exit codes: `0` = runnable (possibly with warnings), `1` = hard failures. CI-friendly.

### Try it without building

```console
$ curl -fsSL https://raw.githubusercontent.com/Zdgsd/rattle-doctor/main/install.sh | bash
```

One command installs the doctor and the prebuilt AnTT into ~/.local/bin.
AnTT is statically linked against musl — it runs on any x86_64 Linux,
verified in a bare ubuntu:22.04 container. The Rattle compiler joins the
install when the bootstrap lands.

Building AnTT from source takes ~12 minutes on 8 cores (see
[bench/GOLDEN.md](bench/GOLDEN.md)); the prebuilt binary skips that. Prefer
the direct download? The binary is also a release asset, with its sha256
beside it.

## What it checks

| Check | Source of truth |
|---|---|
| WSL2 present, WSL1 vs WSL2 kernel | `/proc/version`, `uname -r` |
| Arch = x86_64 (ARM64 → emulation warning) | Rattle README: "x86-64 Linux" |
| Bash ≥ 4.4 | `rattle/bootstrap.sh` |
| GNU coreutils ≥ 8.31 | Rattle README |
| rustup + `x86_64-unknown-linux-musl` target | README build section (bootstrap stage 0) |
| Bazel matches `.bazelversion` (9.3.1), bazelisk preferred | `rattle/.bazelversion` |
| Lean toolchain (optional, x86-model only) | `x86-model/lakefile.lean` |
| Disk ≥ 100 GB, RAM vs 32 GiB benchmark | README Testing section |
| Checkout on ext4, not `/mnt/c` | issue #42 |
| `core.autocrlf`, CRLF scan of `.antt` files | issue #19 / PR #40 |
| Reserved names, `*` paths, dangling symlinks | issue #42 |
| First-run smoke: `antt check --allow-holes` on a fixture | the antt skill's loop |

## Reproductions

- **[qedrattlers](https://qedrattlers.xyz)** ([github.com/qedrattlers](https://github.com/qedrattlers)) — a published checker binary, a pinned toolchain, one command from AnTT program to verdict, and a differential harness against the built ELF. It built its checker bootstrap on the [antt-v0.0.0 release](https://github.com/Zdgsd/rattle-doctor/releases/tag/antt-v0.0.0): 2,646 declarations admitted on percolator-antt in ~98 s.

## macOS (Apple silicon)

Rattle targets x86-64 Linux, but two native Apple silicon routes exist, and
the doctor's CI runs `macos-latest` on every push (the macOS job exercises
the ARM64 check row). This section collects them so macOS users land on one
page instead of hunting three:

- **[xymoxy/rattle](https://github.com/xymoxy/rattle)** — self-hosted
  arm64-macos port of the compiler & AnTT prover: full build, byte-identical
  fixed point, pure-Rattle Mach-O backend, prebuilt release.
- **[jiayaoqijia/rattle-arm](https://github.com/jiayaoqijia/rattle-arm)** —
  adds a darwin memory module, so `--process-memory` and the scripts that
  read /proc stop being Linux-only. Its docs answer the footprint question:
  macOS's footprint leaves out unchanged file pages and counts compressed
  or swapped memory, so the same memory limit means different things on the
  two platforms (antt's own library: 121 MB footprint on macOS vs 132 MB
  VmRSS on Linux ARM, 32 MB of it file pages).

The doctor itself is a bash script: it checks the machine, not the platform.

## Docs

- [docs/setup.md](docs/setup.md) — reproducible install: `wsl --install` → toolchain → clone on ext4 → bootstrap → first programs
- [docs/troubleshooting.md](docs/troubleshooting.md) — real failures mapped to their issues
- [docs/first-run.md](docs/first-run.md) — minimal AnTT check + example walkthrough *(transcript lands with a real WSL2 run)*
- [docs/agent-harness.md](docs/agent-harness.md) — the proof loop that doesn't compact context (issue #31)
- [PLAN.md](PLAN.md) — research notes and roadmap

## Help wanted

- **Run it.** `./rattle-doctor ~/rattle` and paste the output into [issue #1](https://github.com/Zdgsd/rattle-doctor/issues/1). WSL2 boxes, especially ARM64, especially under 32 GiB of RAM.
- **Transcribe.** Real-machine transcripts become docs. Yours included.
- **Translate.** The docs are English-only; a Chinese-speaking community is already asking ([anthropics/rattle#10](https://github.com/anthropics/rattle/issues/10)).
- **Fix.** A wrong ✓ or a missing ✗ is a bug. Open an issue.

## Status

**v0.1.7.** An unofficial companion — not an Anthropic project, not a port. Rattle itself is a research preview: *not maintained, not accepting contributions, not for production*. This just tries to be one of the people who makes it easier to use.

Every push runs the doctor on `ubuntu-latest`, `windows-latest` and `macos-latest` (see Actions) — the Windows job reproduces [issue #42](https://github.com/anthropics/rattle/issues/42)'s failed checkout and [issue #19](https://github.com/anthropics/rattle/issues/19)'s CRLF trap on real Git for Windows, and the macOS job exercises the ARM64 row. The transcripts are the proof the docs are honest.

Apache-2.0, like the repo it serves.
