#!/bin/bash
# build-speed.sh — "how can this build be made faster?" answered with numbers.
#
# Four cold builds of AnTT under one moment's conditions (8 cores), then the
# host bootstrap that the 01:04 reboot killed:
#   T1  default profile (fat LTO, codegen-units=1) — the golden baseline setup
#   T2  fast knobs (lto=false, codegen-units=16)   — what bootstrap.sh's fast path uses
#   T3  sccache cold   — first build with the wrapper; fills the cache
#   T4  sccache warm   — the after-a-reboot rebuild; should collapse toward T2's size
#
# Results land in research-lab/build-speed.txt. Run: bench/build-speed.sh
set -u
. "$HOME/.cargo/env"
cd "$HOME/rattle-src/antt" || exit 1
unset RUSTFLAGS
OUT="$HOME/workspace/rattle-fame/research-lab/build-speed.txt"

echo "=== $(date -u +%FT%TZ) build-speed measurement ($(nproc) cores, post-reboot) ===" | tee "$OUT"

t() { date +%s; }

# T1: default profile — reproduces the golden 12m51s setup
rm -rf /dev/shm/bs-default
A=$(t); RUSTC_WRAPPER= cargo build --release -p antt --target-dir /dev/shm/bs-default >/tmp/bs-default.log 2>&1; rc1=$?; B=$(t)
echo "default-cold=$((B-A))s exit=$rc1" | tee -a "$OUT"

# T2: fast knobs — the delta a source-builder can buy with config alone
rm -rf /dev/shm/bs-fast
A=$(t); RUSTC_WRAPPER= cargo build --release -p antt --target-dir /dev/shm/bs-fast \
  --config profile.release.lto=false --config profile.release.codegen-units=16 >/tmp/bs-fast.log 2>&1; rc2=$?; B=$(t)
echo "fast-knobs-cold=$((B-A))s exit=$rc2" | tee -a "$OUT"

# T3+T4: sccache — cold then warm
rm -rf /dev/shm/bs-sccache
A=$(t); RUSTC_WRAPPER="$HOME/.local/bin/sccache" cargo build --release -p antt --target-dir /dev/shm/bs-sccache >/tmp/bs-sccache.log 2>&1; rc3=$?; B=$(t)
echo "sccache-cold=$((B-A))s exit=$rc3" | tee -a "$OUT"

rm -rf /dev/shm/bs-sccache2
A=$(t); RUSTC_WRAPPER="$HOME/.local/bin/sccache" cargo build --release -p antt --target-dir /dev/shm/bs-sccache2 >/tmp/bs-sccache2.log 2>&1; rc4=$?; B=$(t)
echo "sccache-warm=$((B-A))s exit=$rc4" | tee -a "$OUT"

sccache --show-stats 2>&1 | head -8 | tee -a "$OUT"

# Free the measurement dirs, then the host bootstrap (stage 0-5)
rm -rf /dev/shm/bs-*
echo "=== host bootstrap (stage 0-5) ===" | tee -a "$OUT"
rm -rf /dev/shm/rattle-host
cp -r "$HOME/rattle-src" /dev/shm/rattle-host
cd /dev/shm/rattle-host/rattle && ./bootstrap.sh >/tmp/host-bootstrap2.log 2>&1
echo "bootstrap-exit=$?" | tee -a "$OUT"
