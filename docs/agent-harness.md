# The agent harness

Rattle's real audience may be agents: the proofs are exactly the kind of
goal-chasing an LLM does well, and the repo already ships agent skills for
the loop. What [issue #31](https://github.com/anthropics/rattle/issues/31)
asks for is the missing piece — a harness that doesn't compact context.

## The problem

An agent proving a Rattle program holds three kinds of state:

1. **The conversation** — prose, reasoning, the story of the attempt.
2. **The goal state** — open goals, the facts each may use, what's admitted.
3. **The code** — the `.rt`/`.antt` files on disk.

Compaction eats (1) first. If the goal state lives only in the conversation,
it dies with it, and the agent re-derives it every turn — or worse, invents
facts that were never printed. The harness moves (2) out of the conversation
and into a file: `harness/ledger.md`.

## The loop

```console
$ harness.sh check my-crate/src/Lib.antt   # check, refresh the ledger
$ harness.sh next                          # the one action for this turn
# ... fill the goal in the editor ...
$ harness.sh check my-crate/src/Lib.antt   # re-check; the ledger shrinks
```

- `check` runs `antt check --goals --allow-holes`, captures every goal with
  the facts in scope, and writes the ledger.
- `next` prints exactly one action: the first open goal. One goal per turn.
- `ledger` prints the whole stable state.

The agent never re-reads the conversation to know what's open. It re-reads
the ledger, which costs nothing to regenerate and never compacts.

## Scope of v0

This runs the **AnTT level**: check, goals, ledger. The prebuilt binary does
all of it today — no bootstrap required. The **bazel level** (`bazel run
//PKG:NAME.dev`, where the rattle skill lives: crate contracts, loop
invariants, the ruleset) needs the bootstrapped compiler; `harness.sh dev`
joins it when `build/rattle` lands.

## Rules (from the rattle skill, kept by discipline)

- Never guess a name: copy it from the goal block the check printed.
- One goal per turn. Close it, re-check, move to the next.
- Never get a pass by weakening a contract or adding `proved = False`.
- Facts come from what the check printed — `known.STEP.FIELD`, never invented.
