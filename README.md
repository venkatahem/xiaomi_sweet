# Redmi Note 10 Pro / Pro Max (`sweet` / `sweetin`) — AospExtended `11.x`

Reproducible build setup, local manifests, Ubuntu 20.04 Docker environment, helper scripts, and security patch documentation for building **AospExtended `v8.7` (Android 11)** on **MIUI 12.5 prebuilt vendor** (`BUILD_WITHOUT_VENDOR := true`) with **Linux `4.14.336` LTS** and **LineageOS `18.1` security patch overrides**.

## Verified First Build

- **ROM zip:** `AospExtended-v8.7-sweet-UNOFFICIAL-20270101-1041.zip` (`675M`, MD5 `a63f7fb7a5d13018356df1c23369bce6`)
- **Kernel:** Linux `4.14.336` LTS (`vendor/sweet-stock_defconfig`, built with `LLVM=1 LLVM_IAS=1`)
- **Images verified:** `boot.img` (`128M`, includes `388K` `sdmmagpie.dtb`), `dtbo.img` (`32M`, `dtbo_count: 1`, `sweet-sdmmagpie-overlay.dtbo`), `vbmeta.img` (`8K`), `recovery.img` (`128M`)
- **OTA assert:** `sweet,sweetin`

## Forked Repositories

| Path | Fork | Branch | Notes |
|---|---|---|---|
| `device/xiaomi/sweet` | https://github.com/venkatahem/android_device_xiaomi_sweet | `11.x` | `aosp_sweet`, 120Hz defaults, cutout protection, ZRAM, `V12.5.10.0.RKFINXM` fingerprint, `LLVM=1 LLVM_IAS=1` |
| `vendor/xiaomi/sweet` | https://github.com/venkatahem/proprietary_vendor_xiaomi_sweet | `lineage-18.1` | Non-OSS MIUI 12 Android 11 blobs |
| `kernel/xiaomi/sweet` | https://github.com/venkatahem/kernel_xiaomi_sweet | `a11/main` | Linux `4.14.336` LTS with `sweet-stock_defconfig` & build fixes |
| `vendor/aosp` | https://github.com/venkatahem/platform_vendor_aosp | `11.x` | Unified `PATH`/`LD_LIBRARY_PATH` & `dtb.img` `$$(find ...)` fix in `kernel.mk` |
| `hardware/aosp/interfaces` | https://github.com/venkatahem/platform_hardware_aosp_interfaces | `11.x` | `smartcharge@1.0` set to `system_ext_specific: true` |
| `device/aosp/sepolicy` | https://github.com/venkatahem/platform_device_aosp_sepolicy | `11.x` | Smartcharge `sysfs_battery_supply` rules moved to `common/vendor/` |
| `frameworks/base` | https://github.com/venkatahem/platform_frameworks_base | `11.x` | Backported `SQLiteTokenizer.OPTION_CHECK_BRACKETS` from LineageOS `18.1` |
| *(reference)* | https://github.com/venkatahem/overlays_sweet | `V12.0.10.0.RKFINXM` | Reference MIUI 12 `sweetin` overlays dump |
| *(manifest)* | https://github.com/venkatahem/manifest | `11.x` | Forked AospExtended `11.x` manifest |

All 6 build-fix repos above are automatically pulled via [`local_manifests/sweet.xml`](local_manifests/sweet.xml). Security-patched AOSP drop-ins (**79** repos from LineageOS `lineage-18.1`) are pulled via [`local_manifests/lineage_asb.xml`](local_manifests/lineage_asb.xml).

## Repository Layout

- `local_manifests/sweet.xml` — device, vendor, `4.14.336` kernel, and 4 patched AEX `11.x` forks
- `local_manifests/lineage_asb.xml` — 79 LineageOS `18.1` ASB drop-in overrides
- `Dockerfile.aex11` — Ubuntu 20.04 Android 11 build container (`libncurses5`, `libtinfo5`, `python2` + `python3`, `openjdk-8/11`, `ccache`, `repo`)
- `setup_host.sh` — installs Docker, detects WSL2, builds `aex11-builder` image
- `build_aex11.sh` — configures `ccache` (`50G`), runs `repo init`/`sync`, `lunch aosp_sweet-userdebug`, and `m aex`
- `docs/RESOURCES.md` — full resource & firmware breakdown
- `docs/SECURITY_PATCHES.md` — LineageOS `18.1` ASB strategy & 43 cherry-pick targets

## Quick Start

### 1. Prepare Host (Docker + Swap)
Recommended host specs: **15+ GiB RAM + 24 GiB swap**, 16+ CPU threads, ~250 GB+ free disk.

On **WSL2**, add to `%UserProfile%\.wslconfig` and run `wsl --shutdown`:
```ini
[wsl2]
swap=24GB
```

Install Docker and build the Ubuntu 20.04 container:
```bash
./setup_host.sh
newgrp docker   # or reopen your terminal
```

### 2. Sync & Build Inside Container
```bash
mkdir -p ~/.ccache
docker run --rm -it \
  -v "$PWD:/home/builder/android" \
  -v "$HOME/.ccache:/home/builder/.ccache" \
  aex11-builder \
  bash ./build_aex11.sh
```

Useful environment overrides:
- `SYNC_JOBS=4` (default; avoids `android.googlesource.com` HTTP `429` rate limits)
- `SKIP_SYNC=1` (skip `repo sync` on rebuilds)
- `JOBS=8` (default; tune based on RAM/swap)

### 3. Flashing Notes (`sweetin`)
1. Flash final official Android 11 MIUI 12.5 firmware (**`V12.5.10.0.RKFINXM`**) first — required because `BUILD_WITHOUT_VENDOR := true`.
2. Flash `out/target/product/sweet/AospExtended-v8.7-sweet-UNOFFICIAL-*.zip` in recovery and **format data** on first install.
3. Verify boot, 120Hz toggle & default peak refresh rate, front-camera cutout protection, ZRAM (`cat /proc/swaps`), RIL/VoLTE/IMS, Wi-Fi/BT, camera (64MP Pro / 108MP Pro Max), side fingerprint, audio/Dirac, LiveDisplay, and check `adb logcat` / `dmesg` for SELinux denials.

## Troubleshooting
- **`HTTP 429` / `RESOURCE_EXHAUSTED` during `repo sync`:** Lower `SYNC_JOBS` (`SYNC_JOBS=2` or `-j1`) and sync only the failed repo paths, then resume with `SKIP_SYNC=1 bash ./build_aex11.sh`.
- **Docker `permission denied` on `/var/run/docker.sock`:** Run `newgrp docker` or open a new terminal session after `setup_host.sh`.
- **OOM during Soong/R8:** Ensure at least `24G` swap is active and keep `JOBS=8` (or lower to `JOBS=4`).

## Credits
- Base device/vendor trees & overlays reference: [AdarshGrewal](https://github.com/AdarshGrewal)
- Linux `4.14.336` kernel base: [fiqri19102002/android_kernel_xiaomi_sweet](https://github.com/fiqri19102002/android_kernel_xiaomi_sweet)
- Base ROM: [AospExtended](https://github.com/AospExtended)
- Security patch overrides: [LineageOS (`lineage-18.1`)](https://github.com/LineageOS)
