#!/bin/bash
#
# run-qemu.sh - Boot Buildroot ARM64 image in QEMU
#
# Usage: ./run-qemu.sh
# Exit QEMU: Ctrl+A, then X
#

# Configuration
BUILDROOT_DIR="$HOME/buildroot-workspace/buildroot-2026.05"
KERNEL="$BUILDROOT_DIR/output/images/Image"
ROOTFS="$BUILDROOT_DIR/output/images/rootfs.ext2"

# QEMU options
MACHINE="virt"
CPU="cortex-a53"
CORES=4          # Number of CPU cores
RAM="1G"         # RAM size

# Check files exist
if [ ! -f "$KERNEL" ]; then
    echo "ERROR: Kernel not found at $KERNEL"
    echo "Did you run 'make' in Buildroot?"
    exit 1
fi

if [ ! -f "$ROOTFS" ]; then
    echo "ERROR: Rootfs not found at $ROOTFS"
    echo "Did you run 'make' in Buildroot?"
    exit 1
fi

# Show info
echo "======================================"
echo "Booting QEMU ARM64 with Buildroot"
echo "======================================"
echo "Kernel:  $KERNEL"
echo "Rootfs:  $ROOTFS"
echo "CPU:     $CPU x $CORES cores"
echo "RAM:     $RAM"
echo ""
echo "To exit QEMU: Ctrl+A, then X"
echo "======================================"
echo ""

# Run QEMU
qemu-system-aarch64 \
    -M "$MACHINE" \
    -cpu "$CPU" \
    -smp "$CORES" \
    -m "$RAM" \
    -kernel "$KERNEL" \
    -drive file="$ROOTFS",if=none,format=raw,id=hd0 \
    -device virtio-blk-device,drive=hd0 \
    -append "rootwait root=/dev/vda console=ttyAMA0" \
    -nographic
