cat > fetch.sh <<'EOF'
#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p dioxide/rootfs dioxide/kernel

# 1. Kernel - Debian 6.12 LTS, short name
V=6.12.117
if [ ! -f dioxide/kernel.deb ]; then
  wget -O dioxide/kernel.deb "http://deb.debian.org/debian/pool/main/l/linux-signed-amd64/linux-image-$V+deb13-amd64_${V}-1_amd64.deb"
fi
cd dioxide/kernel
ar x ../kernel.deb
tar -xf data.tar.xz
cd ../..

# 2. Precompiled glibc + coreutils + bash base
if [ ! -f dioxide/rootfs/bin/ls ]; then
  sudo guix shell debootstrap -- debootstrap --variant=minbase trixie dioxide/rootfs http://deb.debian.org/debian
fi

# 3. Put kernel modules into rootfs
cp -a dioxide/kernel/lib/modules dioxide/rootfs/lib/
cp dioxide/kernel/boot/vmlinuz-* dioxide/vmlinuz

echo "DONE. Kernel: dioxide/vmlinuz"
echo "Rootfs: dioxide/rootfs"
ls dioxide/rootfs/bin/ls dioxide/rootfs/lib/x86_64-linux-gnu/libc.so.6
EOF
chmod +x fetch.sh