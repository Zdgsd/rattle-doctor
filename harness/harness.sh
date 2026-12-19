#!/usr/bin/env bash
# shellcheck disable=SC2016
# harness.sh — the agent's proof loop, v0 (AnTT level).
#
# The harness keeps stable proof state in a ledger file: open goals, the
# facts each may use, and the next action. Conversation compaction does not
# erase the ledger (anthropics/rattle#31).
#
# Usage:
#   harness.sh check FILE|DIR [antt flags...]   check, refresh the ledger
#   harness.sh ledger                           print the ledger
#   harness.sh next                             print the next action only
#
# Env: ANTT            antt binary (default: antt on PATH)
#      HARNESS_LEDGER  ledger path (default: harness/ledger.md)
#
# Important: the ledger records AnTT's real exit status. --allow-holes can
# return success while goals remain, so exit 0 is not the same as proved.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
LEDGER="${HARNESS_LEDGER:-$HERE/ledger.md}"
ANTT="${ANTT:-antt}"

cmd="${1:-next}"
CHECK_STATUS=0
CHECK_OUTPUT=""

run_check() {
  local target="$1"; shift
  local out
  if out="$("$ANTT" check --goals --allow-holes "$@" "$target" 2>&1)"; then
    CHECK_STATUS=0
  else
    CHECK_STATUS=$?
  fi
  CHECK_OUTPUT="$out"
}

write_ledger() {
  local target="$1"; shift
  local out status summary goals first goal_name
  run_check "$target" "$@"
  out="$CHECK_OUTPUT"
  status="$CHECK_STATUS"
  summary="$(printf '%s\n' "$out" | grep -E 'declaration\(s\) admitted|refused|error' | head -5 || true)"
  goals="$(printf '%s\n' "$out" | grep -A6 'goal ?' | head -80 || true)"
  first="$(printf '%s\n' "$out" | grep -m1 'goal ?' || true)"

  {
    printf '# Proof ledger - %s\n\n' "$target"
    printf 'Regenerated %s by harness.sh. This file is the stable state an agent re-reads every turn.\n\n' "$(date -u +%Y-%m-%dT%H:%MZ)"
    printf '## Checker status\n\n'
    printf -- '- AnTT process exit code: %s\n' "$status"
    if [ "$status" -eq 0 ]; then
      printf -- '- The command exited successfully. Because it uses --allow-holes, this does NOT mean all goals are closed.\n\n'
    else
      printf -- '- The command failed. Fix the checker error before treating the goal list as current.\n\n'
    fi
    printf '## Verdict summary\n\n%s\n\n' "$summary"
    printf '## Open goals (with the facts they may use)\n\n%s\n\n' "$goals"
    printf '## Next action\n\n'
    if [ "$status" -ne 0 ]; then
      printf 'Fix the first AnTT error in the verdict output, then rerun harness.sh check. Do not treat this failed check as a proof result.\n'
    elif [ -n "$first" ]; then
      goal_name="$(printf '%s' "$first" | sed -E 's/.*goal (\?[A-Za-z0-9_]+).*/\1/')"
      printf 'Fill %s - the goal block above lists the facts in scope. One goal per turn; re-run harness.sh check after filling.\n' "$goal_name"
    else
      printf 'No open goals were printed. Inspect the checker summary, then run the Rattle/Bazel-level checks when the compiler is available.\n'
    fi
  } > "$LEDGER"

  cat "$LEDGER"
  return "$status"
}

case "$cmd" in
  check)
    write_ledger "${2:?usage: harness.sh check FILE|DIR [antt flags...]}" "${@:3}"
    ;;
  ledger)
    if [ -f "$LEDGER" ]; then cat "$LEDGER"; else echo "no ledger yet - run: harness.sh check FILE|DIR" >&2; exit 1; fi
    ;;
  next)
    if [ -f "$LEDGER" ]; then
      sed -n '/## Next action/,$p' "$LEDGER" | tail -n +2
    else
      echo "no ledger yet - run: harness.sh check FILE|DIR" >&2
      exit 1
    fi
    ;;
  *)
    echo "usage: harness.sh check FILE|DIR [antt flags...] | ledger | next" >&2
    exit 2
    ;;
esac
