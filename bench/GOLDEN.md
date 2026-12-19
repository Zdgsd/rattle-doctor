# Golden baseline

The canonical numbers this project publishes. Every row was produced by
`bench/bench.sh` on a recorded host — numbers without a host are rumors.
Reproduce: `RATTLE_SRC=<checkout> ./bench/bench.sh`. Raw history:
[results.md](results.md).

## Baseline 1 — 2026-12-18

Host: Linux 5.15.0-208-generic / 8 cores / 144 GiB RAM (Ubuntu 22.04 sandbox).
Toolchain: rustup 1.29.4; pinned nightly 1.99.0-nightly (d453bdd8f)
pre-fetched via `rustup show`, so the cold build is build time, not download.

| Measurement | Value | What it means |
|---|---|---|
| doctor (readiness check) | 55–63 ms | Instant. The first thing a user runs costs nothing. |
| AnTT cold build | 771 s (12 min 51 s) | The wall. One slow build before anything exists. |
| AnTT incremental rebuild | 76 ms | After the first build, a one-file edit recompiles in a blink. |
| antt check on the primer toy | 327 ms (exit 0) | A real proof-check is sub-second. |

### Reading

The first run is one 13-minute build, then everything is instant. That
asymmetry is the story. Rattle's compile-speed claim ("10x faster debug
builds than Rust") is about the loop — and the loop measured 76 ms here.
The full compiler's bootstrap (4–6 h, ~100 GB) sits on top of this, which is
the argument for prebuilt binaries ([anthropics/rattle#13](https://github.com/anthropics/rattle/issues/13)):
nobody should pay 13 minutes plus 4–6 hours just to say hello to the language.

### Caveats

- One host, one run each (doctor measured twice: 55/63 ms). The cold build
  has no variance figure until a second host runs it. **Cross-check:** the
  rig's container run (fresh ubuntu:22.04, 8 cores) measured the AnTT build
  at 11 min 22 s — two hosts, two environments, ~12 min both times. The
  number holds; variance within a host is still unmeasured.
- 8 cores; more cores should shrink the cold build, and a laptop WSL2 box
  will be slower.
- The incremental number touches one arbitrary source file. A change inside
  a deep dependency crate rebuilds more than 76 ms.
