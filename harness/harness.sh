#!/usr/bin/env bash
# shellcheck disable=SC2016  # printf format strings hold backticks and `?hole` names verbatim; no expansion wanted
# harness.sh — the agent's proof loop, v0 (AnTT level).
#
# Why this exists: agents write the proofs, but conversation context
# compacts, and the goal state dies with it (anthropics/rattle#31). The
# harness keeps the stable state in a ledger file — open goals, the facts
# each may use, the one next action. An agent runs `harness.sh next` every
# turn instead of remembering; compaction costs nothing.
#
# Scope: v0 runs the AnTT level (check + goals + ledger), which the prebuilt
# binary already does. The bazel level (`bazel run //PKG:NAME.dev`, the
# rattle skill's home turf) needs the bootstrapped compiler; `harness.sh dev`
# joins it when build/rattle lands.
#
# Usage:
#   harness.sh check FILE|DIR [antt flags...]   check, refresh the ledger
#   harness.sh ledger                           print the ledger
#   harness.sh next                             print the next action only
#
# Env: ANTT            antt binary (default: antt on PATH)
#      HARNESS_LEDGER  ledger path (default: harness/ledger.md)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="${HARNESS_LEDGER:-$HERE/ledger.md}"
ANTT="${ANTT:-antt}"

cmd="${1:-next}"

run_check() {
  local target="$1"; shift
  "$ANTT" check --goals --allow-holes "$@" "$target" 2>&1 || true
}

write_ledger() {
  local target="$1"; shift
  local out first
  out="$(run_check "$target" "$@")"
  {
    printf '# Proof ledger — %s\n\n' "$target"
    printf '_Regenerated %s by harness.sh. The stable state an agent re-reads every turn; the prose around it is what compaction eats._\n\n' "$(date -u +%Y-%m-%dT%H:%MZ)"
    printf '## Verdict\n\n```\n%s\n```\n\n' "$(printf '%s\n' "$out" | grep -E 'declaration\(s\) admitted|refused|error' | head -5)"
    printf '## Open goals (with the facts they may use)\n\n```\n%s\n```\n\n' "$(printf '%s\n' "$out" | grep -A6 'goal ?' | head -80)"
    printf '## Next action\n\n'
    first="$(printf '%s\n' "$out" | grep -m1 'goal ?' || true)"
    if [ -n "$first" ]; then
      printf 'Fill `%s` — the goal block above lists the facts in scope. One goal per turn; re-run `harness.sh check` after filling.\n' "$(printf '%s' "$first" | sed -E 's/.*goal (\?[A-Za-z0-9_]+).*/\1/')"
    else
      printf 'No open goals. Run the bazel-level loop (`bazel run //PKG:NAME.dev`) once build/rattle exists.\n'
    fi
  } > "$LEDGER"
  cat "$LEDGER"
}

case "$cmd" in
  check)
    write_ledger "${2:?usage: harness.sh check FILE|DIR [antt flags...]}" "${@:3}"
    ;;
  ledger)
    if [ -f "$LEDGER" ]; then cat "$LEDGER"; else echo "no ledger yet — run: harness.sh check FILE|DIR" >&2; exit 1; fi
    ;;
  next)
    if [ -f "$LEDGER" ]; then
      sed -n '/## Next action/,$p' "$LEDGER" | tail -n +2
    else
      echo "no ledger yet — run: harness.sh check FILE|DIR" >&2
      exit 1
    fi
    ;;
  *)
    echo "usage: harness.sh check FILE|DIR [antt flags...] | ledger | next" >&2
    exit 2
    ;;
esac
