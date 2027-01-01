# LineageOS `18.1` Security Patches on AospExtended `11.x`

AospExtended `11.x` stopped receiving updates in Dec 2021 (`PLATFORM_SECURITY_PATCH := 2021-11-05`), whereas `LineageOS/android` branch `lineage-18.1` continues to backport Android Security Bulletins (`PLATFORM_SECURITY_PATCH := 2024-02-05`, with ASB backport manifest updates up to `2026-11-02`).

## 1. Automatic Drop-In Overrides (`local_manifests/lineage_asb.xml`)

**79 vanilla AOSP repositories** in AEX `11.x` (not forked by AEX) have been replaced directly with LineageOS `lineage-18.1` patched forks via [lineage_asb.xml](local_manifests/lineage_asb.xml) (including `cts` to match LineageOS `external/pdfium`; reverted `prebuilts/abi-dumps/vndk`, `packages/services/Mms`, and `frameworks/opt/net/wifi` to stay compatible with AEX `11.x`'s `frameworks/native` and `frameworks/base`). Key security-critical ones include:

- `external/boringssl`, `external/expat`, `external/freetype`, `external/icu`, `external/libexif`, `external/libpng`, `external/libxml2`, `external/openssh`, `external/pdfium`, `external/skia`, `external/sqlite`, `external/toybox`, `external/webp`, `external/zlib`
- Media decoders: `external/aac`, `external/dng_sdk`, `external/giflib`, `external/libavc`, `external/libhevc`, `external/libjpeg-turbo`, `external/libvpx`, `external/sonivox`, `external/tremolo`
- Core system & networking: `system/apex`, `system/ca-certificates`, `system/extras`, `system/gsid`, `system/libhidl`, `system/nfc`, `system/timezone`, `packages/modules/DnsResolver`, `packages/modules/CaptivePortalLogin`, `packages/modules/CellBroadcastService`, `frameworks/minikin`, `frameworks/opt/net/wifi`

Copy **both** manifests into `.repo/local_manifests/` after `repo init`:

```bash
mkdir -p .repo/local_manifests
cp local_manifests/sweet.xml local_manifests/lineage_asb.xml .repo/local_manifests/
```

## 2. AEX-Forked Repos Requiring Selective Cherry-Picks (43 Repos)

Both AospExtended `11.x` and LineageOS `lineage-18.1` maintain forks of these 43 repos, so they cannot be blindly swapped without losing AEX features. After syncing, fetch `lineage-18.1` as a remote and cherry-pick ASB/CVE commits (prioritize `frameworks/base`, `frameworks/av`, `frameworks/native`, `bionic`, `art`, `libcore`, `system/core`, `system/bt`, `system/netd`, `system/vold`, `system/sepolicy`, `packages/apps/Bluetooth`, `packages/apps/PermissionController`, `packages/providers/MediaProvider`, and bump `PLATFORM_SECURITY_PATCH` in `build/make/core/version_defaults.mk` once patched):

| Path | AEX `11.x` Repo | LineageOS `lineage-18.1` Source |
|---|---|---|
| `art` | `AospExtended/platform_art` | `LineageOS/android_art` |
| `bionic` | `AospExtended/platform_bionic` | `LineageOS/android_bionic` |
| `bootable/recovery` | `AospExtended/platform_bootable_recovery` | `LineageOS/android_bootable_recovery` |
| `build/make` | `AospExtended/platform_build` | `LineageOS/android_build` |
| `build/soong` | `AospExtended/platform_build_soong` | `LineageOS/android_build_soong` |
| `development` | `AospExtended/platform_development` | `LineageOS/android_development` |
| `external/e2fsprogs` | `AospExtended/platform_external_e2fsprogs` | `LineageOS/android_external_e2fsprogs` |
| `external/gptfdisk` | `AospExtended/platform_external_gptfdisk` | `LineageOS/android_external_gptfdisk` |
| `external/robolectric-shadows` | `AospExtended/platform_external_robolectric-shadows` | `LineageOS/android_external_robolectric-shadows` |
| `frameworks/av` | `AospExtended/platform_frameworks_av` | `LineageOS/android_frameworks_av` |
| `frameworks/base` | `AospExtended/platform_frameworks_base` | `LineageOS/android_frameworks_base` |
| `frameworks/native` | `AospExtended/platform_frameworks_native` | `LineageOS/android_frameworks_native` |
| `frameworks/opt/telephony` | `AospExtended/platform_frameworks_opt_telephony` | `LineageOS/android_frameworks_opt_telephony` |
| `hardware/nxp/nfc` | `AospExtended/platform_hardware_nxp_nfc` | `LineageOS/android_hardware_nxp_nfc` |
| `libcore` | `AospExtended/platform_libcore` | `LineageOS/android_libcore` |
| `packages/apps/Bluetooth` | `AospExtended/platform_packages_apps_Bluetooth` | `LineageOS/android_packages_apps_Bluetooth` |
| `packages/apps/Camera2` | `AospExtended/platform_packages_apps_Camera2` | `LineageOS/android_packages_apps_Camera2` |
| `packages/apps/Contacts` | `AospExtended/platform_packages_apps_Contacts` | `LineageOS/android_packages_apps_Contacts` |
| `packages/apps/DeskClock` | `AospExtended/platform_packages_apps_DeskClock` | `LineageOS/android_packages_apps_DeskClock` |
| `packages/apps/Dialer` | `AospExtended/platform_packages_apps_Dialer` | `LineageOS/android_packages_apps_Dialer` |
| `packages/apps/DocumentsUI` | `AospExtended/platform_packages_apps_DocumentsUI` | `LineageOS/android_packages_apps_DocumentsUI` |
| `packages/apps/Gallery2` | `AospExtended/platform_packages_apps_Gallery2` | `LineageOS/android_packages_apps_Gallery2` |
| `packages/apps/ManagedProvisioning` | `AospExtended/platform_packages_apps_ManagedProvisioning` | `LineageOS/android_packages_apps_ManagedProvisioning` |
| `packages/apps/Messaging` | `AospExtended/platform_packages_apps_Messaging` | `LineageOS/android_packages_apps_Messaging` |
| `packages/apps/PermissionController` | `AospExtended/platform_packages_apps_PackageInstaller` | `LineageOS/android_packages_apps_PackageInstaller` |
| `packages/apps/Settings` | `AospExtended/platform_packages_apps_Settings` | `LineageOS/android_packages_apps_Settings` |
| `packages/apps/SettingsIntelligence` | `AospExtended/platform_packages_apps_SettingsIntelligence` | `LineageOS/android_packages_apps_SettingsIntelligence` |
| `packages/apps/Stk` | `AospExtended/platform_packages_apps_Stk` | `LineageOS/android_packages_apps_Stk` |
| `packages/apps/ThemePicker` | `AospExtended/platform_packages_apps_ThemePicker` | `LineageOS/android_packages_apps_ThemePicker` |
| `packages/apps/WallpaperPicker2` | `AospExtended/platform_packages_apps_WallpaperPicker2` | `LineageOS/android_packages_apps_WallpaperPicker2` |
| `packages/inputmethods/LatinIME` | `AospExtended/platform_packages_inputmethods_LatinIME` | `LineageOS/android_packages_inputmethods_LatinIME` |
| `packages/providers/DownloadProvider` | `AospExtended/platform_packages_providers_DownloadProvider` | `LineageOS/android_packages_providers_DownloadProvider` |
| `packages/providers/MediaProvider` | `AospExtended/platform_packages_providers_MediaProvider` | `LineageOS/android_packages_providers_MediaProvider` |
| `packages/providers/TelephonyProvider` | `AospExtended/platform_packages_providers_TelephonyProvider` | `LineageOS/android_packages_providers_TelephonyProvider` |
| `packages/services/Telecomm` | `AospExtended/platform_packages_services_Telecomm` | `LineageOS/android_packages_services_Telecomm` |
| `packages/services/Telephony` | `AospExtended/platform_packages_services_Telephony` | `LineageOS/android_packages_services_Telephony` |
| `system/bt` | `AospExtended/platform_system_bt` | `LineageOS/android_system_bt` |
| `system/core` | `AospExtended/platform_system_core` | `LineageOS/android_system_core` |
| `system/media` | `AospExtended/platform_system_media` | `LineageOS/android_system_media` |
| `system/netd` | `AospExtended/platform_system_netd` | `LineageOS/android_system_netd` |
| `system/sepolicy` | `AospExtended/platform_system_sepolicy` | `LineageOS/android_system_sepolicy` |
| `system/update_engine` | `AospExtended/platform_system_update_engine` | `LineageOS/android_system_update_engine` |
| `system/vold` | `AospExtended/platform_system_vold` | `LineageOS/android_system_vold` |

> **Tip:** To inspect LineageOS ASB commits for any repo above after syncing:
> ```bash
> git remote add los https://github.com/LineageOS/android_frameworks_av.git
> git fetch los lineage-18.1
> git log --oneline --since="2021-11-01" los/lineage-18.1
> ```
>
> **Important:** Do **not** bump `PLATFORM_SECURITY_PATCH` in `build/make/core/version_defaults.mk` until you actually cherry-pick the corresponding ASB commits for the AEX-forked repos above.
