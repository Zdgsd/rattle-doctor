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

## Transcript (TODO: real WSL2 box)

- [ ] `rattle-doctor` output on WSL2 (kernel line, all checks)
- [ ] `antt check` session with one real goal
- [ ] `bazel run //examples:exprc.dev` timing (edit→binary in incremental mode)
- [ ] Bootstrap wall-clock time on the box used
