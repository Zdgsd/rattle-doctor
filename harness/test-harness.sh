#!/usr/bin/env bash
# Copyright 2026 Zdgsd
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAKE_ANTT="$TMP/fake-antt"
TARGET="$TMP/fixture.antt"
touch "$TARGET"

cat > "$FAKE_ANTT" <<'FAKE'
#!/usr/bin/env bash
printf '1 declaration(s) admitted, 0 rejected, 1 with holes\n'
printf 'goal ?finish : Unit\n'
exit "${FAKE_ANTT_EXIT:-0}"
FAKE
chmod +x "$FAKE_ANTT"

# A failed checker must still write the ledger and preserve its exact exit code.
set +e
ANTT="$FAKE_ANTT" FAKE_ANTT_EXIT=7 HARNESS_LEDGER="$TMP/failed.md" \
  "$ROOT/harness/harness.sh" check "$TARGET" > "$TMP/failed.out" 2>&1
failed_status=$?
set -e

[ "$failed_status" -eq 7 ] || {
  echo "expected failed checker exit code 7, got $failed_status" >&2
  exit 1
}
grep -Fq 'AnTT process exit code: 7' "$TMP/failed.md"
grep -Fq 'Fix the first AnTT error' "$TMP/failed.md"

# A successful --allow-holes check must still disclose that goals can be open.
ANTT="$FAKE_ANTT" FAKE_ANTT_EXIT=0 HARNESS_LEDGER="$TMP/passed.md" \
  "$ROOT/harness/harness.sh" check "$TARGET" > "$TMP/passed.out"
grep -Fq 'AnTT process exit code: 0' "$TMP/passed.md"
grep -Fq 'does NOT mean all goals are closed' "$TMP/passed.md"
grep -Fq 'Fill ?finish' "$TMP/passed.md"

echo "harness tests passed"
