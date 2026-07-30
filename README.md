# Buildroot QEMU ARM64 - Custom Linux Image

Custom Buildroot configuration for building a Linux ARM64 image with **PREEMPT_RT kernel** and **vim editor**, designed to run in **QEMU**.

Built and tested by Yaron Ankori as part of embedded Linux BSP learning journey.

## Features

- ✅ **PREEMPT_RT kernel** (real-time)
- ✅ **vim** editor (full version, not BusyBox vi)
- ✅ **rt-tests** package (includes cyclictest)
- ✅ **BusyBox** utilities
- ✅ **ARM64 Cortex-A53** target
- ✅ Custom hostname: **yaronbeagle**
- ✅ 4 CPU cores + 1GB RAM in QEMU

## Requirements

### System Requirements

- **OS**: Ubuntu 20.04+ (or similar Linux distribution)
- **Disk**: 20+ GB free space
- **RAM**: 8+ GB recommended
- **CPU**: Multi-core (build uses all cores)

### Software Dependencies

Install required packages on Ubuntu:

```bash
sudo apt update
sudo apt install -y \
    build-essential \
    libncurses-dev \
    git \
    wget \
    cpio \
    unzip \
    rsync \
    bc \
    file \
    qemu-system-arm
```

## Quick Start

### 1. Download Buildroot 2026.05

```bash
mkdir -p ~/buildroot-workspace
cd ~/buildroot-workspace
wget https://buildroot.org/downloads/buildroot-2026.05.tar.gz
tar xf buildroot-2026.05.tar.gz
cd buildroot-2026.05
```

### 2. Apply This Configuration

Copy the `.config` file from this repository to your Buildroot directory:

```bash
cp /path/to/this-repo/.config .
```

Or use the defconfig if provided:

```bash
cp /path/to/this-repo/configs/yaron_qemu_defconfig configs/
make yaron_qemu_defconfig
```

### 3. Build the Image

```bash
make -j$(nproc)
```

⏱️ **Build time**: 1-3 hours (first build), 5-15 minutes (incremental)

The build downloads sources, compiles the toolchain, kernel, packages, and creates the rootfs.

### 4. Copy the QEMU Boot Script

```bash
cp /path/to/this-repo/scripts/run-qemu.sh .
chmod +x run-qemu.sh
```

### 5. Boot in QEMU

```bash
./run-qemu.sh
```

You should see:
- Kernel boot messages (~10-30 seconds)
- Login prompt: `yaronbeagle login:`

### 6. Login

```
yaronbeagle login: root
Password: (just press Enter - no password)
```

You're in! 🎉

### 7. Exit QEMU

Press: `Ctrl+A`, then release, then press `X`

## Testing the Build

### Verify PREEMPT_RT Kernel

Inside the VM:

```bash
uname -a
```

Should show `PREEMPT_RT` in output:
```
Linux yaronbeagle 6.18.7 #2 SMP PREEMPT_RT ... aarch64 GNU/Linux
```

### Test Real-Time Latency

```bash
# Simple test (10 seconds)
cyclictest -t -p90 -i 1000 -l 10000 -q

# Long test with load
dd if=/dev/urandom of=/dev/null &
cyclictest -t -p90 -i 1000 -l 100000 -q
pkill dd
```

Expected results in QEMU:
- **Max latency**: ~1-5 ms (QEMU adds emulation overhead)
- **Real hardware**: 20-100 μs (much better!)

### Try Vim

```bash
vim /etc/hostname
```

## Manual QEMU Command

If not using `run-qemu.sh`:

```bash
qemu-system-aarch64 \
    -M virt \
    -cpu cortex-a53 \
    -smp 4 \
    -m 1G \
    -kernel output/images/Image \
    -drive file=output/images/rootfs.ext2,if=none,format=raw,id=hd0 \
    -device virtio-blk-device,drive=hd0 \
    -append "rootwait root=/dev/vda console=ttyAMA0" \
    -nographic
```

## What Gets Built

After successful build, `output/images/` contains:

```
Image           - Linux kernel (ARM64)
rootfs.ext2     - Root filesystem (ext2 format)
rootfs.tar      - Root filesystem (tar archive)
```

## Configuration Details

Key settings enabled in the defconfig:

| Setting | Value | Purpose |
|---------|-------|---------|
| `BR2_aarch64` | y | 64-bit ARM |
| `BR2_cortex_a53` | y | Cortex-A53 CPU |
| `BR2_LINUX_KERNEL` | y | Include kernel |
| `BR2_LINUX_KERNEL_CONFIG_FRAGMENT_FILES` | RT config | PREEMPT_RT |
| `BR2_PACKAGE_BUSYBOX_SHOW_OTHERS` | y | Show vim option |
| `BR2_PACKAGE_VIM` | y | vim editor |
| `BR2_PACKAGE_RT_TESTS` | y | cyclictest tool |
| `BR2_TARGET_GENERIC_HOSTNAME` | "yaronbeagle" | Custom hostname |

## File Structure

```
this-repo/
├── README.md                    ← This file
├── .config                      ← Full Buildroot config (or defconfig)
├── configs/
│   └── yaron_qemu_defconfig    ← Compact config (recommended)
└── scripts/
    └── run-qemu.sh              ← QEMU boot helper
```

## Customization

### Change Hostname

Edit in menuconfig:
```bash
make menuconfig
# System configuration → System hostname
```

### Add Packages

```bash
make menuconfig
# Target packages → [find and enable]
make -j$(nproc)  # Rebuild
```

### Configure Kernel

```bash
make linux-menuconfig
make linux-rebuild
make -j$(nproc)
```

### Save Your Changes

```bash
make savedefconfig
# Creates 'defconfig' with your changes
# Copy to configs/your_name_defconfig
```

## Troubleshooting

### Build Fails

- Check disk space: `df -h`
- Check dependencies installed
- Check download URLs accessible
- Try: `make -j1` (single-threaded to see errors clearer)

### QEMU Won't Boot

- Verify images exist: `ls output/images/`
- Check kernel and rootfs paths
- Try different `-cpu` value

### Vim Not Available

- Ensure `BR2_PACKAGE_BUSYBOX_SHOW_OTHERS=y` is set
- Then enable `BR2_PACKAGE_VIM`
- Rebuild

### cyclictest Not Found

- Ensure `BR2_PACKAGE_RT_TESTS=y` is set
- Rebuild: `make -j$(nproc)`

## Additional Testing on Real Hardware

To use with real BeagleY-AI:
1. Adapt configuration for BeagleY-AI defconfig
2. Change kernel to TI-supported version
3. Add device tree for k3-am67a-beagley-ai
4. Flash to SD card

## Learning Resources

- [Buildroot Manual](https://buildroot.org/downloads/manual/manual.html)
- [PREEMPT_RT Wiki](https://rt.wiki.kernel.org/)
- [QEMU Documentation](https://www.qemu.org/docs/master/)

## Author

**Yaron Ankori** - Embedded Linux BSP Engineer

## License

Personal learning project - MIT License equivalent for the configurations.

## Notes

- **PREEMPT_RT** provides bounded (not absolute) latency guarantees
- QEMU adds emulation overhead - real hardware performs much better
- The build is fully reproducible with this defconfig

---

*Built as part of the "complete BSP mastery" learning journey*
*Successfully tested: July 30, 2026*
