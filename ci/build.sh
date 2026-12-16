#!/bin/bash
# Runs inside an Arch Linux ARM (aarch64) container. The repository is mounted at /work.
# Builds the package with makepkg and writes artifacts + a pacman repo database to /work/out.
set -euo pipefail

REPO_NAME="${REPO_NAME:-schildichat-rpi}"

# --- base system --------------------------------------------------------------
pacman-key --init
pacman-key --populate archlinuxarm
sed -i 's/^#\?ParallelDownloads.*/ParallelDownloads = 8/; s/^CheckSpace/#CheckSpace/' /etc/pacman.conf
# pacman's download sandbox (Landlock) does not work in every container runtime.
grep -q '^DisableSandbox' /etc/pacman.conf || sed -i '/^\[options\]/a DisableSandbox' /etc/pacman.conf
# The rootfs ships a kernel + firmware meant for real boards; useless (and hook-heavy) in a container.
pacman -Rdd --noconfirm linux-aarch64 linux-firmware 2>/dev/null || true
pacman -Syu --noconfirm --needed base-devel git sudo rustup jdk-openjdk \
  clang cmake protobuf pkgconf openssl

# --- unprivileged build user --------------------------------------------------
useradd -m builder
echo 'builder ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/builder
sudo -u builder rustup default stable

mkdir -p /build /work/out
cp /work/PKGBUILD /build/
chown -R builder:builder /build /work/out

# Keep the container's disk usage down: no debug packages, all cores.
cat >> /etc/makepkg.conf <<EOF
MAKEFLAGS="-j$(nproc)"
PKGEXT='.pkg.tar.zst'
EOF

cd /build
sudo -u builder makepkg --printsrcinfo > /work/.SRCINFO
sudo -u builder makepkg --syncdeps --noconfirm --cleanbuild

cp /build/*.pkg.tar.zst /work/out/

# --- single-package pacman repo database (uploaded to the rolling "repo" release)
cd /work/out
repo-add "${REPO_NAME}.db.tar.gz" ./*.pkg.tar.zst
# GitHub release assets can't be symlinks: replace them with real copies.
rm -f "${REPO_NAME}.db" "${REPO_NAME}.files"
cp "${REPO_NAME}.db.tar.gz" "${REPO_NAME}.db"
cp "${REPO_NAME}.files.tar.gz" "${REPO_NAME}.files"
sha256sum ./*.pkg.tar.zst > sha256sums.txt
chown -R "${HOST_UID:-0}:${HOST_GID:-0}" /work/out /work/.SRCINFO
ls -la /work/out
