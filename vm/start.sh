#!/bin/bash
# MikroTik CHR test VM
# 
# Port forwarding:
#   localhost:2280  → VM:80  (HTTP / REST API)
#   localhost:2222  → VM:22  (SSH)
#
# Default: admin / (no password)

VM_DIR="$(dirname "$0")"

qemu-system-x86_64 \
  -name "cloud-key-chr-test" \
  -machine type=q35,accel=kvm \
  -cpu host \
  -smp 2 \
  -m 256M \
  -drive file="$VM_DIR/chr-test.qcow2",format=qcow2,if=virtio \
  -device virtio-net,netdev=net0 \
  -netdev user,id=net0,hostfwd=tcp::2280-:80,hostfwd=tcp::2222-:22 \
  -nographic \
  -serial mon:stdio \
  "$@"
