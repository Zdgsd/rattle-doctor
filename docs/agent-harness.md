# The agent harness

Rattle's real audience may be agents: the proofs are exactly the kind of
goal-chasing an LLM does well, and the repo already ships agent skills for
the loop. What [issue #31](https://github.com/anthropics/rattle/issues/31)
asks for is the missing piece: a harness that doesn't compact context.

## The problem

An agent proving a Rattle program holds three kinds of state:

1. **The conversation** - prose, reasoning, the story of the attempt.
2. **The goal state** - open goals, the facts each may use, what's admitted.
3. **The code** - the .rt/.antt files on disk.

Compaction eats (1) first. If the goal state lives only in the conversation,
it dies with it, and the agent re-derives it every turn - or worse, invents
facts that were never printed. The harness moves (2) out of the conversation
and into a file: harness/ledger.md.

## The loop

    $ harness/harness.sh check my-crate/src/Lib.antt   # check, refresh the ledger
    $ harness/harness.sh next                          # the one action for this turn
    # ... fill the goal in the editor ...
    $ harness/harness.sh check my-crate/src/Lib.antt   # re-check; the ledger shrinks

- check runs antt check --goals --allow-holes, captures goals and their
  context, writes the ledger, and **returns AnTT's original process exit code**.
- next prints the next action: the first open goal.
- ledger prints the whole stable state.

The exit code matters. Earlier versions swallowed nonzero checker exits,
which could make a failed proof check look like a successful harness run.
The harness now records the exact exit code and returns it after writing
the ledger. Because the command uses --allow-holes, exit code 0 can still
mean that goals remain open; the ledger states that explicitly.

The agent never re-reads the conversation to know what's open. It re-reads
the ledger, which costs nothing to regenerate and never compacts.

## Scope of v0

This runs the **AnTT level**: check, goals, ledger. The prebuilt binary does
all of it today - no bootstrap required. The **Bazel level** (bazel run
//PKG:NAME.dev, where the Rattle skill lives: crate contracts, loop
invariants, the ruleset) needs the bootstrapped compiler; the next layer
joins it when build/rattle lands.

## Test it

Run bash harness/test-harness.sh. It uses a fake AnTT executable to verify
that:
- a nonzero checker status is preserved after the ledger is written;
- the ledger records the checker status;
- --allow-holes success is not described as proof completion;
- the next open goal is surfaced.

## Rules (from the rattle skill, kept by discipline)

- Never guess a name: copy it from the goal block the check printed.
- One goal per turn. Close it, re-check, move to the next.
- Never get a pass by weakening a contract or adding proved = False.
- Facts come from what the check printed - known.STEP.FIELD, never invented.
