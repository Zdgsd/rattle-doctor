#!/usr/bin/env bash
# Boot a real Windows 11 under QEMU TCG (no KVM here) to test rattle-doctor on a
# real Windows kernel + WSL2. ISO + VHD live on the RAM disk (/dev/shm) because
# persistent disk is 98% full; this script lives on disk so it survives reboots.
set -uo pipefail
VM=/dev/shm/rattle-win
SRC="$(cd "$(dirname "$0")" && pwd)"   # where this script + autounattend.xml live
ISO=$VM/win11.iso
VHD=$VM/win11.qcow2
FLOPPY=$VM/autounattend.img
MON=$VM/monitor.sock
SWTPM_SOCK=/tmp/swtpm-rattle.sock

[ -f "$ISO" ] || { echo "NO ISO yet at $ISO — start the download first."; exit 1; }
mkdir -p "$VM"

# 1. autounattend floppy (FAT12, 1.44 MiB) — Windows Setup reads it from removable media
[ -f "$FLOPPY" ] || dd if=/dev/zero of="$FLOPPY" bs=1k count=1440 status=none
mformat -i "$FLOPPY" :: >/dev/null 2>&1 || true
mcopy -i "$FLOPPY" "$SRC/autounattend.xml" ::autounattend.xml >/dev/null 2>&1 || true
echo "floppy:"; mdir -i "$FLOPPY" :: 2>/dev/null | grep -i autounattend || echo "  (autounattend NOT on floppy!)"

# 2. VHD (qcow2, 40G sparse, on the RAM disk)
[ -f "$VHD" ] || qemu-img create -f qcow2 "$VHD" 40G >/dev/null

# 3. kill any previous instance + stale monitor socket
pkill -f qemu-system-x86_64 2>/dev/null; sleep 1
[ -S "$MON" ] && rm -f "$MON"

# 3b. swtpm: external TPM emulator (QEMU 6.2's internal emulator needs a peer
#     chardev). swtpm refuses /dev/shm here, so its socket lives in /tmp.
mkdir -p /tmp/rattle-tpm; rm -f "$SWTPM_SOCK"
swtpm socket --tpm2 --tpmstate dir=/tmp/rattle-tpm --ctrl type=unixio,path="$SWTPM_SOCK" --daemon && sleep 1
[ -S "$SWTPM_SOCK" ] && echo "swtpm up" || echo "swtpm FAILED (continuing without TPM)"

# 4. Launch. TCG (-cpu Max = widest emulated CPU, includes vmx so WSL2's nested
#    Hyper-V can enable). OVMF UEFI + TPM satisfy Win11's gates. IDE disk + e1000
#    net = drivers WinPE always has. Monitor socket for screendump; VNC :1.
qemu-system-x86_64 \
  -name ratt…n2 \
  -machine q35 \
  -cpu Max \
  -m 8G \
  -smp 4 \
  -bios /usr/share/qemu/OVMF.fd \
  -chardev socket,id=chrtpm,path="$SWTPM_SOCK" \
  -tpmdev emulator,id=tpm0,chardev=chrtpm \
  -device tpm-tis,tpmdev=tpm0 \
  -drive if=ide,file="$ISO",media=cdrom,index=2 \
  -drive if=ide,file="$VHD",format=qcow2,index=0 \
  -fda "$FLOPPY" \
  -netdev user,id=n0,hostfwd=tcp::2222-:22 \
  -device e1000,netdev=n0 \
  -display none -vnc :1 \
  -serial file:"$VM/serial.log" \
  -monitor unix:"$MON",server,nowait \
  -daemonize
echo "qemu launched. Monitor: $MON | VNC :1 | SSH host:2222"
