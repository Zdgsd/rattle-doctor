#!/usr/bin/env bash
# bench.sh — golden benchmark v0.
#
# The numbers this project publishes: what a fresh user feels first.
#   1. doctor           how fast the readiness check runs
#   2. antt cold build  cargo build --release -p antt from clean
#   3. antt increment   touch one source file, rebuild (the edit->binary loop)
#   4. antt check       one real proof-check, on the primer toy
#
# Every run appends a row to bench/results.md with host and UTC stamp.
# bench/GOLDEN.md holds the canonical baseline quoted in README and releases.
#
# Usage: bench.sh [--quick]    # --quick skips the cold build
# Env:   RATTLE_SRC            rattle checkout (default: ~/rattle-src)
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(dirname "$HERE")"
RATTLE_SRC="${RATTLE_SRC:-$HOME/rattle-src}"
RESULTS="$HERE/results.md"
QUICK="${1:-}"

host() { printf '%s / %s cores / %s RAM' "$(uname -sr)" "$(nproc)" "$(free -h | awk '/Mem:/{print $2}')"; }
now()  { date +%s.%N; }
ms()   { awk "BEGIN{printf \"%.0f\", ($2-$1)*1000}"; }
row()  { printf '| %s | %s | %s |\n' "$(date -u +%Y-%m-%dT%H:%MZ)" "$1" "$2" >> "$RESULTS"
         printf '  %-16s %s\n' "$1:" "$2"; }

if [ ! -d "$RATTLE_SRC/antt" ]; then
  echo "bench: no antt checkout at $RATTLE_SRC — set RATTLE_SRC, or clone anthropics/rattle there" >&2
  exit 2
fi

echo "rattle-doctor bench v0 — $(date -u +%Y-%m-%dT%H:%MZ)"
echo "host: $(host)"
echo "checkout: $RATTLE_SRC"

if [ ! -f "$RESULTS" ]; then
  printf '# bench results\n\nRaw numbers, newest last. Golden baseline: [GOLDEN.md](GOLDEN.md).\n\n| when (UTC) | measurement | value |\n|---|---|---|\n' > "$RESULTS"
fi

# 1. doctor
t0=$(now); (cd "$REPO" && ./rattle-doctor >/dev/null 2>&1); t1=$(now)
row doctor "$(ms "$t0" "$t1") ms"

command -v cargo >/dev/null 2>&1 || { echo "  no cargo on PATH — skipping AnTT rows (install rustup)"; exit 0; }
# shellcheck disable=SC1091
. "$HOME/.cargo/env" 2>/dev/null

# 2. AnTT cold build (cargo clean first — full rebuild, no cache mercy)
if [ "$QUICK" != "--quick" ]; then
  (cd "$RATTLE_SRC/antt" && cargo clean >/dev/null 2>&1) || true
  t0=$(now)
  (cd "$RATTLE_SRC/antt" && cargo build --release -p antt >/dev/null 2>&1); rc=$?
  t1=$(now)
  if [ "$rc" -eq 0 ]; then row "antt cold build" "$(ms "$t0" "$t1") ms"
  else row "antt cold build" "FAILED (exit $rc)"; fi
fi

# 3. incremental rebuild — the edit->binary loop a daily user lives in
RS=$(find "$RATTLE_SRC/antt" -name '*.rs' -not -path '*/target/*' | head -1)
if [ -n "$RS" ]; then
  touch "$RS"
  t0=$(now)
  (cd "$RATTLE_SRC/antt" && cargo build --release -p antt >/dev/null 2>&1); t1=$(now)
  row "antt incremental" "$(ms "$t0" "$t1") ms"
fi

# 4. antt check on the primer toy — one real proof-check
ANTT="$RATTLE_SRC/antt/target/release/antt"
if [ -x "$ANTT" ]; then
  t0=$(now)
  "$ANTT" check --allow-holes "$RATTLE_SRC/antt/docs/primer/src/Toy.antt" >/dev/null 2>&1; rc=$?
  t1=$(now)
  row "antt check (toy)" "$(ms "$t0" "$t1") ms (exit $rc)"
else
  echo "  antt binary missing — cold build failed or was skipped"
fi
