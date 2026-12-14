# Source patches for LineageOS 19.1

`apply-patches.sh` applies these in the order below. They were made against
the LineageOS 19.1 branch heads and AOSP `android-12.1.0_r22`, the revisions
a plain `repo sync` of `lineage-19.1` checks out.

| Directory | Project | Patches |
|---|---|---|
| `art` | art | Preview 2: JIT cache through ashmem when memfd_create is missing |
| `build_make` | build/make | Preview 2: OTA device assert; J1: legacy LZ4HC EROFS system image |
| `frameworks_av` | frameworks/av | Preview 2: HAL1 camera service, CameraSource, codec lists |
| `frameworks_base` | frameworks/base | Preview 2: camera2 legacy shim and JNI, brightness, library fsync; J1: Watchdog skips graphics HALs |
| `frameworks_native` | frameworks/native | Preview 2: 32-bit binder ABI symbols |
| `hardware_broadcom_wlan` | hardware/broadcom/wlan | Preview 2: Wi-Fi HAL on the 3.10 bcmdhd driver |
| `packages_modules_adb` | packages/modules/adb | Preview 2: legacy USB ADB transport (android_usb) |
| `system_bt` | system/bt | Preview 2: no fatal error without real-time scheduling |
| `system_core` | system/core | Preview 2 + J1: reboot to recovery without /misc |
| `system_netd` | system/netd | Preview 2: xt_qtaguid traffic control, no eBPF |
| `hardware_lineage_interfaces` | hardware/lineage/interfaces | Preview 2 fork: legacy camera device build fix |
| `packages_apps_Settings` | packages/apps/Settings | Preview 2 fork: no dumpstate HAL lookup (none on these devices) |
| `packages_apps_SetupWizard` | packages/apps/SetupWizard | Preview 2 fork: Welcome screen fits small displays |
| `system_bpf` | system/bpf | Preview 2 fork: bpfloader without kernel eBPF |
| `system_libhidl` | system/libhidl | Preview 2 fork: no false race warning for manifest HALs |
| `system_vold` | system/vold | Preview 2 fork: unsupported project quota is not fatal |
| `external_minijail` | external/minijail | Upstream 7e8cd81: check `feof()` instead of a stale `errno` at the end of a seccomp policy file (Android 12 media services aborted with "getmultiline() failed") |

The `0001-SM-T560-Preview-2-*.patch` files are the `preview2.patch` files of
the Aleksa-1st `*-preview2-patches` repositories, unchanged (a short header
is prepended). The fork patches are the corresponding commits of the
Aleksa-1st forks. Credit for them goes to AOSP, LineageOS and the SM-T560
Preview 2 port contributors; they keep their Apache 2.0 license.
