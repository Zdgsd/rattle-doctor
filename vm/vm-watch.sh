#!/bin/bash
# vm-watch.sh — wait for the Windows 11 VM's SSH, then drive WSL2 + the doctor
# headlessly. Runs in the background; every step logs to vm-watch.log, so the
# transcript survives even if a step needs manual intervention.
#
# Observation without a vision model: the GUI screen is OCR'd periodically while
# waiting (tesseract), and SSH is the definitive "Windows is up" signal.
VM=/dev/shm/rattle-win
LOG=$VM/vm-watch.log
PW=***
SSH="sshpass -p $PW ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o ServerAliveInterval=15 -p 2222 tester@localhost"
SCP="sshpass -p $PW scp -P 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
MON=$VM/monitor.sock
DOCTOR="$HOME/workspace/rattle-doctor/rattle-doctor"

say()  { printf '\n=== %s ===\n' "$*" | tee -a "$LOG"; }
run()  { say "SSH> $*"; $SSH "$*" 2>&1 | tee -a "$LOG"; }
ocr()  {  # screendump + OCR the current GUI into the log (best-effort)
  python3 -c "import socket,time;s=socket.socket(socket.AF_UNIX);s.connect('$MON');s.sendall(b'screendump $VM/watch.ppm\n');time.sleep(1.2);s.recv(4096)" 2>/dev/null
  [ -f "$VM/watch.ppm" ] && python3 -c "from PIL import Image;Image.open('$VM/watch.ppm').save('$VM/watch.png')" 2>/dev/null
  [ -f "$VM/watch.png" ] && command -v tesseract >/dev/null && { echo "--- screen OCR ---" >> "$LOG"; tesseract "$VM/watch.png" - 2>/dev/null | grep -v '^\s*$' | head -8 >> "$LOG"; }
}
wait_ssh() {  # wait_ssh <tries> <sleep_s> <label>
  local n=$1 s=$2 lbl=$3 i
  for i in $(seq 1 "$n"); do
    $SSH "echo ok" >/dev/null 2>&1 && return 0
    sleep "$s"
  done
  say "STUCK: $lbl — SSH did not return after $((n*s))s"
  return 1
}

: > "$LOG"
say "watcher started $(date -u '+%F %T UTC')"

# ---- Phase 1: wait for Windows to finish installing + sshd to come up ----
say "PHASE 1: waiting for SSH (TCG install is slow; up to ~4h). OCR snapshots every 10 min."
up=0
for i in $(seq 1 240); do
  if $SSH "echo SSH-UP" >/dev/null 2>&1; then up=1; break; fi
  [ $((i % 10)) -eq 0 ] && ocr
  sleep 60
done
[ "$up" = 1 ] || { say "PHASE 1 FAILED: no SSH after 4h — last OCR above"; exit 1; }
say "PHASE 1 OK: SSH is up — Windows installed, sshd running"
run "hostname; wsl --status 2>&1 | head -3; echo '---'; wsl --list --verbose 2>&1 | head -3"

# ---- Phase 2: enable WSL2 features ----
say "PHASE 2: enabling WSL2 features (Subsystem-Linux + VirtualMachinePlatform)"
run "dism /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart"
run "dism /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart"

# ---- Phase 3: reboot so the features take effect ----
say "PHASE 3: rebooting to apply the features"
run "shutdown /r /t 5"
wait_ssh 45 20 "post-feature-enable reboot" || exit 1
say "PHASE 3 OK: SSH returned after reboot"

# ---- Phase 4: install Ubuntu under WSL2 ----
say "PHASE 4: wsl --set-default-version 2 + install Ubuntu-24.04"
run "wsl --set-default-version 2"
run "wsl --install -d Ubuntu-24.04 --no-launch"
# wsl --install may reboot the guest; give SSH time to come back either way
wait_ssh 45 20 "Ubuntu install / possible reboot" || exit 1
run "wsl --list --verbose"

# ---- Phase 5: run rattle-doctor inside WSL2 ----
say "PHASE 5: copying the doctor in + running it on a real WSL2 kernel"
$SCP "$DOCTOR" tester@localhost:rattle-doctor 2>&1 | tee -a "$LOG"
run "wsl -d Ubuntu-24.04 bash -c 'uname -r; cat /proc/version | head -1; echo ===; bash /mnt/c/Users/tester/rattle-doctor'"
say "PHASE 5 done — WSL2 transcript above. Full log: $LOG"
say "WATCHER COMPLETE $(date -u '+%F %T UTC')"
