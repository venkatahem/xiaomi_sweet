# Redmi Note 10 Pro (`sweet` / `sweetin`) — Android 11 AospExtended (MIUI Vendor)

## Cloned Repositories

All three reference repositories have been shallow-cloned on branch `lineage-18.1` (Android 11 / R) into the standard AOSP layout:

| Local Path | Fork (`origin`) | Upstream | Branch | Role |
|---|---|---|---|---|
| `device/xiaomi/sweet` | https://github.com/venkatahem/android_device_xiaomi_sweet | https://github.com/AdarshGrewal/android_device_xiaomi_sweet | `11.x` | Device tree (MIUI prebuilt vendor, `aosp_sweet`, `vendor/sweet-stock_defconfig`) |
| `vendor/xiaomi/sweet` | https://github.com/venkatahem/proprietary_vendor_xiaomi_sweet | https://github.com/AdarshGrewal/proprietary_vendor_xiaomi_sweet | `lineage-18.1` | Proprietary blobs (non-OSS, targets MIUI 12 Android 11 vendor) |
| `kernel/xiaomi/sweet` | https://github.com/venkatahem/kernel_xiaomi_sweet | https://github.com/fiqri19102002/android_kernel_xiaomi_sweet | `a11/main` | Linux `4.14.336` LTS kernel (`vendor/sweet-stock_defconfig`, Clang compile) |
| `references/overlays_sweet` | https://github.com/venkatahem/overlays_sweet | https://github.com/AdarshGrewal/overlays_sweet | `V12.0.10.0.RKFINXM` | Reference MIUI 12 overlays dump for `sweetin` (outside build tree) |

*(Previous `4.14.180` kernel fork remains untouched at https://github.com/venkatahem/android_kernel_xiaomi_sweet.)*

Each local clone has `origin` pointed at `venkatahem` and `upstream` pointed at `AdarshGrewal`.

> **Note:** `AdarshGrewal` also hosts `-oss` vendor repos (`proprietary_vendor_xiaomi_sweet-oss`, `proprietary_vendor_xiaomi_sm6150-common-oss`) and `12` branches. Those are intentionally **not** used here because you requested Android 11 on MIUI firmware.

## Base ROM Source — AospExtended 11.x (`v8.7`)

- **Manifest (fork):** `https://github.com/venkatahem/manifest.git` — branch **`11.x`** (`android-11.0.0_r46` base)
- **Manifest (upstream):** `https://github.com/AospExtended/manifest.git` (last updated `2021-12-02`, **`PLATFORM_SECURITY_PATCH := 2021-11-05`**, `RQ3A.211001.001`)
- **Latest Android 11 ASB alternative:** `LineageOS/android` branch **`lineage-18.1`** has **`PLATFORM_SECURITY_PATCH := 2024-02-05`** with manifest ASB backport updates as recent as `2026-11-02`.
- **Kernel toolchain:** AEX `vendor/aosp/config/BoardConfigKernel.mk` uses `prebuilts/clang/host/linux-x86/clang-r383902b` (included in `default.xml`).
- **Already included in AEX `11.x` manifest** (no extra repos needed in local manifest):
  - `device/qcom/sepolicy`, `device/qcom/sepolicy_vndr`, `device/qcom/sepolicy-legacy-um`
  - `hardware/lineage/livedisplay` (provides `lineage.livedisplay@2.0-service-sdm`)
  - `hardware/qcom-caf/common` and `hardware/qcom-caf/sm8150/{audio,display,media}`
  - `vendor/qcom/opensource/fm-commonsys` (`fmapp2` / `FM2`), `libfmjni`, `wfd-commonsys`, `power`
  - `packages/apps/Snap`, `tools/extract-utils`, `prebuilts/extract-tools`
  - Xiaomi HIDL interfaces (`ITouchFeature`) are bundled inside `device/xiaomi/sweet/interfaces/`

## `sweetin` & MIUI Firmware Details

- **Device assertions:** `TARGET_OTA_ASSERT_DEVICE := sweet,sweetin` (`BoardConfig.mk`)
- **Variant detection:** `device/xiaomi/sweet/init/init_sweet.cpp` checks `ro.boot.hwc` and `ro.boot.product.hardware.sku`:
  - `GLOBAL` → `M2101K6G` (`sweet`, `V12.0.10.0.RKFEUXM`)
  - `INDIA` + `std` → `M2101K6P` (`sweetin`, Redmi Note 10 Pro, updated to `V12.5.10.0.RKFINXM`)
  - `INDIA` + `pro` → `M2101K6I` (`sweetin`, Redmi Note 10 Pro Max, updated to `V12.5.10.0.RKFINXM`)
- **`sweetin` RRO overlays included:** `SweetinproSettingsProvider`, `SweetinproWifiOverlay` (`device/xiaomi/sweet/rro_overlays/`)
- **Target MIUI firmware / blob base:**
  - `proprietary-files.txt` pins blobs from `sweetin-qssi-user-11-RKQ1.200826.002-V12.0.8.0.RKFINXM-release-keys`
  - **Final official Android 11 MIUI 12.5 firmware for `sweetin`:** `V12.5.10.0.RKFINXM` (Jan 2022, Dec 2021 security patch; Recovery/Fastboot/FW-only zips via [Xiaomi Firmware Updater](https://xmfirmwareupdater.com/firmware/sweetin/) / [MiFirm](https://mifirm.net/model/sweetin.ttt)). `venkatahem/overlays_sweet` also has branch `V12.5.1.0.RKFINXM`.
  - **Kernel LTS option:** Forked `kernel/xiaomi/sweet` (`lineage-18.1`) is Linux **`4.14.180`**. An updated Android 11 community kernel (`fiqri19102002/android_kernel_xiaomi_sweet`, branch `a11/main`, updated `2024-03-03`) is Linux **`4.14.336`** (final EOL 4.14 LTS, uses `sweet-stock_defconfig` / `sweet_defconfig` instead of `sweet_user_defconfig`).
  - Because `BUILD_WITHOUT_VENDOR := true`, the device must have matching Android 11 MIUI vendor/firmware flashed.

## Porting Notes (`lineage-18.1` Device Tree → AospExtended `11.x`)

Before running a build on AospExtended `11.x`, adapt these LineageOS-specific items in `device/xiaomi/sweet`:

1. **Product makefile & lunch target:**
   - Replace/rename `lineage_sweet.mk` → `aosp_sweet.mk` (and update `AndroidProducts.mk`).
   - Change `$(call inherit-product, vendor/lineage/config/common_full_phone.mk)` → `$(call inherit-product, vendor/aosp/config/common.mk)`.
   - Change `PRODUCT_NAME := lineage_sweet` → `PRODUCT_NAME := aosp_sweet`.
2. **Overlays (`overlay-lineage/`):**
   - `overlay-lineage/lineage-sdk/` targets LineageSDK (not present in AEX). Remove or relocate any needed values (e.g., `config_haveNotch`, `config_vendorPlatformSignatures`) to AEX/framework overlays if supported.
   - Verify `overlay-lineage/packages/apps/Settings/res/values/config.xml` (`config_fingerprintSensorLocation`, `config_show_min_refresh_rate_switch`) and `overlay-lineage/packages/apps/Dialer/...` exist in AEX's Settings/Dialer packages.
3. **Recovery / FMRadio / Camera:**
   - Confirm `Snap` and `FM2` build cleanly against AEX `11.x` (`platform_packages_apps_Snap`, `vendor/qcom/opensource/fm-commonsys`), and note AEX `common.mk` also includes `GoogleCameraGo` unless `TARGET_SHIP_GCAM_GO := false`.
4. **Device tree `local_manifests/sweet.xml`:**
   - A ready-to-use manifest referencing your `venkatahem` forks is saved at `local_manifests/sweet.xml`.
   - If you run `repo init` / `repo sync` in this directory, move or remove the pre-cloned `device/xiaomi/sweet`, `vendor/xiaomi/sweet`, and `kernel/xiaomi/sweet` folders (or let `repo` manage them via `.repo/local_manifests/sweet.xml`) to avoid `repo sync` conflicts with non-`repo`-managed `.git` directories.

## Quick Start Commands (Not Yet Executed)

1. Install Google's `repo` tool (not currently installed on this machine):
   ```bash
   mkdir -p ~/.bin
   curl https://storage.googleapis.com/git-repo-downloads/repo -o ~/.bin/repo
   chmod a+x ~/.bin/repo
   export PATH="$HOME/.bin:$PATH"
   ```
2. Initialize and sync AospExtended `11.x` (shallow clone saves significant disk/time):
   ```bash
   repo init --depth=1 -u https://github.com/venkatahem/manifest.git -b 11.x
   mkdir -p .repo/local_manifests
   cp local_manifests/sweet.xml local_manifests/lineage_asb.xml .repo/local_manifests/
   repo sync -c -j$(nproc --all) --force-sync --no-clone-bundle --no-tags
   ```
3. Build (after adapting `lineage_sweet.mk` → `aosp_sweet.mk`):
   ```bash
   source build/envsetup.sh
   lunch aosp_sweet-userdebug
   m aex -j$(nproc --all) | tee build.log
   ```
