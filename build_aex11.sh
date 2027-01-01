#!/usr/bin/env bash
# First-build helper for AospExtended 11.x (aosp_sweet) inside aex11-builder container.
set -euo pipefail

ANDROID_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${ANDROID_DIR}"

export USE_CCACHE=1
export CCACHE_EXEC="$(command -v ccache)"
export CCACHE_DIR="${CCACHE_DIR:-${HOME}/.ccache}"
ccache -M 50G

if ! git config --global user.name >/dev/null; then
    git config --global user.name "Venkata Hem"
fi
if ! git config --global user.email >/dev/null; then
    git config --global user.email "dkvhem@gmail.com"
fi

if [ ! -d .repo ]; then
    echo "==> Initializing repo (venkatahem/manifest, branch 11.x)..."
    repo init --depth=1 -u https://github.com/venkatahem/manifest.git -b 11.x
fi

echo "==> Installing local manifests..."
mkdir -p .repo/local_manifests
cp local_manifests/sweet.xml local_manifests/lineage_asb.xml .repo/local_manifests/

if [ "${SKIP_SYNC:-0}" != "1" ]; then
    SYNC_JOBS="${SYNC_JOBS:-4}"
    echo "==> Syncing source tree (SYNC_JOBS=${SYNC_JOBS} to avoid android.googlesource.com 429 limits)..."
    repo sync -c -j"${SYNC_JOBS}" --force-sync --no-clone-bundle --no-tags --optimized-fetch --prune
fi

echo "==> Configuring build environment..."
set +u
source build/envsetup.sh
lunch aosp_sweet-userdebug

echo "==> Building AospExtended 11.x (aosp_sweet)..."
# Cap parallelism slightly on 15 GiB RAM + 24 GiB swap to reduce OOM risk during Soong/R8
JOBS="${JOBS:-8}"
m aex -j"${JOBS}" 2>&1 | tee build.log
