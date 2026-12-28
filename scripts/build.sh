#!/bin/bash
set -e

# Local build script for the custom Linux OS.
# Requirements (Debian/Ubuntu): sudo apt-get install -y build-essential bc bison flex libssl-dev libelf-dev libncurses-dev cpio wget xz-utils qemu-system-x86
# Requirements (Arch): sudo pacman -S base-devel bc bison flex openssl libelf ncurses cpio wget qemu

KERNEL_VERSION=6.12.123
BUSYBOX_VERSION=1.36.1

# Download kernel
if [ ! -d linux ]; then
  wget -q https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-${KERNEL_VERSION}.tar.xz
  tar -xf linux-${KERNEL_VERSION}.tar.xz
  mv linux-${KERNEL_VERSION} linux
fi

# Download and build BusyBox
if [ ! -d busybox-${BUSYBOX_VERSION} ]; then
  wget -q https://busybox.net/downloads/busybox-${BUSYBOX_VERSION}.tar.bz2
  tar -xf busybox-${BUSYBOX_VERSION}.tar.bz2
fi
cd busybox-${BUSYBOX_VERSION}
make defconfig
sed -i 's/# CONFIG_STATIC is not set/CONFIG_STATIC=y/' .config
make -j$(nproc)
rm -rf ../initramfs
mkdir -p ../initramfs
make CONFIG_PREFIX=../initramfs install
cd ..

# Prepare initramfs
cat > initramfs/init <<'EOF'
#!/bin/sh
mount -t proc proc /proc
mount -t sysfs sysfs /sys
mount -t devtmpfs devtmpfs /dev 2>/dev/null || true
echo ""
echo "========================================"
echo "  Custom Linux OS booted successfully!"
echo "  Kernel: $(uname -r)"
echo "========================================"
echo ""
exec /bin/sh
EOF
chmod +x initramfs/init

# Configure kernel
cd linux
make x86_64_defconfig
./scripts/config --set-str LOCALVERSION "-custom"
./scripts/config --disable DEBUG_INFO
./scripts/config --disable MODULES
./scripts/config --set-str INITRAMFS_SOURCE "$(pwd)/../initramfs"
make olddefconfig

# Build
make -j$(nproc) bzImage
cp arch/x86/boot/bzImage ../bzImage
cd ..

echo "Build complete: ./bzImage"
echo "Boot with: qemu-system-x86_64 -kernel bzImage -append 'console=ttyS0' -nographic -m 256M"
