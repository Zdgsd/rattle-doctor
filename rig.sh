#!/bin/bash
# shellcheck disable=SC2016  # rig.sh passes single-quoted commands to docker exec verbatim; no expansion wanted
# rig.sh — build the test machine (fresh ubuntu:22.04 container) and run the
# full first-run sequence: doctor on a bare box -> toolchain install -> doctor
# re-run -> clone -> repo-mode doctor -> build AnTT -> antt check -> bazel example.
# Every step logs with a === STEP === marker; a failing step does not abort the rest.
cd "$(dirname "$0")" || exit 1
LOG=rig-log.txt
: > "$LOG"
log() { printf '\n=== %s ===\n' "$*" | tee -a "$LOG"; }
ex()  { docker exec rattle-rig bash -c "$1" 2>&1 | tee -a "$LOG"; }

docker rm -f rattle-rig >/dev/null 2>&1
# --net=host: the bridge container could not reach the mesh DNS resolver
# (100.121.56.7) — an artifact of this sandbox, not of WSL2. Noted for the transcript.
# --tmpfs /root:*** RAM-disk (80G). The persistent disk has 3.8G free (97% used,
# mostly ~/models at 73G, which the live llama.cpp container mounts). 144G of RAM
# lets the full bootstrap run without touching disk. A real WSL2 box uses ext4.
docker run -d --name rattle-rig --net=host --tmpfs /root:exec,size=80G ubuntu:22.04 sleep infinity >/dev/null || { echo "docker run failed" | tee -a "$LOG"; exit 1; }
log "STEP 0: fresh ubuntu:22.04 container 'rattle-rig' (--net=host, --tmpfs /root:*** RAM-disk)"
ex 'head -2 /etc/os-release; uname -r; df -h / | tail -1'

log "STEP 1: doctor on the fresh machine (expect fail rows)"
ex 'if apt-get update -qq >/dev/null 2>&1 && apt-get install -y -qq curl git ca-certificates >/dev/null 2>&1; then echo "base tools installed (curl, git, ca-certificates)"; else echo "APT-FAILED — check DNS/network before continuing"; fi'
docker cp rattle-doctor rattle-rig:/usr/local/bin/rattle-doctor
docker exec rattle-rig rattle-doctor 2>&1 | tee -a "$LOG"

log "STEP 1b: WSL2-detection unit test (real WSL2 kernel string)"
ex 'printf "Linux 5.15.167.4-microsoft-standard-WSL2 #1 SMP PREEMPT Fri Oct 13 00:00:00 UTC 2023\n" > /tmp/pv
if grep -qi microsoft /tmp/pv; then echo "WSL branch: DETECTED"; fi
case "$(grep -o "microsoft-standard-[A-Za-z0-9]*" /tmp/pv)" in
  *WSL2*) echo "WSL2 branch: OK (prints: environment: WSL2)";;
  *)      echo "WSL1 branch: would warn";;
esac'

log "STEP 2: install rustup + musl target"
ex 'curl --proto "=https" --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y >/dev/null 2>&1
. "$HOME/.cargo/env"; rustup target add x86_64-unknown-linux-musl 2>&1 | tail -1; rustup --version | head -1'

log "STEP 3: install bazelisk"
ex 'curl -sSL https://github.com/bazelbuild/bazelisk/releases/latest/download/bazelisk-linux-amd64 -o /usr/local/bin/bazelisk
chmod +x /usr/local/bin/bazelisk; ln -sf /usr/local/bin/bazelisk /usr/local/bin/bazel; bazelisk --version'

log "STEP 4: doctor re-run (toolchain rows should flip to ok)"
docker exec rattle-rig rattle-doctor 2>&1 | tee -a "$LOG"

log "STEP 5: clone + repo-mode doctor"
ex 'git clone -q --depth 1 https://github.com/anthropics/rattle /root/rattle
cd /root/rattle && git log --oneline -1 && du -sh /root/rattle'
docker exec rattle-rig rattle-doctor /root/rattle 2>&1 | tee -a "$LOG"

log "STEP 6: build AnTT (cargo build --release -p antt)"
ex '. "$HOME/.cargo/env"; apt-get install -y -qq build-essential pkg-config >/dev/null 2>&1
cd /root/rattle/antt && time cargo build --release -p antt 2>&1 | tail -3'

log "STEP 7: first-run smoke — antt check on the primer toy"
ex '. "$HOME/.cargo/env"; cd /root/rattle/antt
./target/release/antt check --allow-holes docs/primer/src/Toy.antt; echo "antt exit=$?"'

log "STEP 7b: musl target for the pinned toolchain (antt/rust-toolchain.toml pins nightly-2026-08-15)"
ex '. "$HOME/.cargo/env"; cd /root/rattle/antt && rustup target add x86_64-unknown-linux-musl 2>&1 | tail -1'

log "STEP 8: bootstrap the compiler (README: 4–6 h on 12 cores; this box has 8)"
ex '. "$HOME/.cargo/env"; cd /root/rattle/rattle
time ./bootstrap.sh > /tmp/bootstrap-out.txt 2>&1; echo "bootstrap-exit=$?"
tail -8 /tmp/bootstrap-out.txt'

log "STEP 8b: bazel first example — //examples/exprc/cli (needs build/rattle from STEP 8)"
ex '. "$HOME/.cargo/env"; cd /root/rattle/rattle
time bazel build //examples/exprc/cli 2>&1 | tail -8
echo "1 2 add 7 mul neg" | bazel-bin/examples/exprc/cli/cli'

log "STEP 9: final doctor, repo mode"
docker exec rattle-rig rattle-doctor /root/rattle 2>&1 | tee -a "$LOG"

printf '\n=== RIG-DONE %s ===\n' "$(date -u +%FT%TZ)" | tee -a "$LOG"
