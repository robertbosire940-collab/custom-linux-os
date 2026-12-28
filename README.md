# Custom Linux OS

A minimal, custom Linux operating system built entirely from source.

## What is in here
- A custom Linux 6.12 LTS kernel (x86_64), built from the official kernel.org tarball.
- A static BusyBox userspace (shell, coreutils, init).
- An initramfs that boots to an interactive shell.
- A GitHub Actions workflow that builds and smoke-tests the whole system in QEMU.

## Is GitHub fully free?
Yes, to start:
- Public repositories are free.
- GitHub Actions gives 2,000 free minutes per month on Linux runners.
- A full build takes roughly 20 to 40 minutes, so you get many free builds per month.
- Artifact storage is limited (500 MB on the free plan); built kernels are kept for 7 days.
For very heavy or frequent builds you may need a paid plan or your own machine.

## How to build

### In GitHub Actions (recommended)
1. Open the "Actions" tab.
2. Select "Build Custom Linux OS".
3. Click "Run workflow".
4. When it finishes, download the `custom-linux-os` artifact (kernel + boot log).

### On your own machine (Arch or Debian/Ubuntu)
Install build tools, then run:

```
./scripts/build.sh
```

Requirements: build-essential, bc, bison, flex, libssl-dev, libelf-dev, libncurses-dev, cpio, wget, qemu-system-x86.

## Booting locally
```
qemu-system-x86_64 -kernel bzImage -append "console=ttyS0" -nographic -m 256M
```

## Customizing
- Kernel options: edit `kernel.config.fragment`, or run `make menuconfig` inside the `linux/` tree.
- Userspace: edit `initramfs/init` or add files to `initramfs/`.
- Kernel version: change `KERNEL_VERSION` in `.github/workflows/build.yml` and `scripts/build.sh`.

## License
MIT
