#!/usr/bin/env bash
# Host setup script for building AospExtended 11.x (Android 11) on Ubuntu 26.04 LTS.
# Recommended: uses an Ubuntu 20.04 Docker container to avoid Python 3.14, GCC,
# OpenJDK 25, and missing libncurses5/libtinfo5 incompatibilities on Ubuntu 26.04.
set -euo pipefail

ANDROID_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing docker.io (requires sudo)..."
sudo apt-get update
sudo apt-get install -y docker.io ccache curl git

REAL_USER="${SUDO_USER:-${USER}}"
echo "==> Enabling Docker service and adding ${REAL_USER} to docker group..."
sudo systemctl enable --now docker || sudo service docker start || true
sudo usermod -aG docker "${REAL_USER}" || true

echo "==> Configuring 24G swap file (15G RAM + 4G swap is tight for Android 11 Soong/R8)..."
if [ -f /swapfile_android ]; then
    echo "    /swapfile_android already exists, skipping."
elif grep -qi microsoft /proc/version 2>/dev/null; then
    echo "    WSL2 detected: increase swap in Windows %UserProfile%\\.wslconfig (e.g. swap=24GB) instead of /swapfile_android."
else
    sudo fallocate -l 24G /swapfile_android
    sudo chmod 600 /swapfile_android
    sudo mkswap /swapfile_android
    sudo swapon /swapfile_android
    echo '/swapfile_android none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi

BUILD_UID="${SUDO_UID:-$(id -u)}"
BUILD_GID="${SUDO_GID:-$(id -g)}"
if [ "${BUILD_UID}" = "0" ] || [ "${BUILD_GID}" = "0" ]; then
    BUILD_UID=1000
    BUILD_GID=1000
fi

echo "==> Building Ubuntu 20.04 Android 11 Docker image (aex11-builder, uid=${BUILD_UID} gid=${BUILD_GID})..."
sudo docker build \
    --build-arg USER_UID="${BUILD_UID}" \
    --build-arg USER_GID="${BUILD_GID}" \
    -t aex11-builder \
    -f "${ANDROID_DIR}/Dockerfile.aex11" \
    "${ANDROID_DIR}"

echo "==> Done! Launch the build container with:"
echo "    docker run --rm -it \\"
echo "      -v ${ANDROID_DIR}:/home/builder/android \\"
echo "      -v ${HOME}/.ccache:/home/builder/.ccache \\"
echo "      aex11-builder"
echo ""
echo "Note: Log out and back in (or run 'newgrp docker') to use docker without sudo."
