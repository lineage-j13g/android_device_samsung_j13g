# What the LineageOS 16.0 sources say

Looked up on 2026-12-27 in the `lineage-16.0` branches on GitHub, and for F22 to F24 in Google's `android-9.0.0_r46`, which LineageOS uses for those parts.

| # | Finding | Where | What follows |
|---|---|---|---|
| F1 | eBPF counting is used if the kernel is 4.9 or newer **and** `ro.product.first_api_level` is 28 or more. If that property is missing, the current SDK (28) counts | `system/netd/libbpf/BpfUtils.cpp`, `hasBpfSupport()` | Do not set a shipping level (D3) |
| F2 | From shipping level 28 on, the build demands full Treble parts | `build/core/config.mk` | One more reason for D3 |
| F3 | A Bluetooth HAL for Linux drivers exists: `android.hardware.bluetooth@1.0-service.btlinux`. It opens `hci0` through the kernel's user channel | `system/bt/vendor_libs/linux/interface` | No `libbt-vendor`, no code of ours |
| F4 | Without `BOARD_WLAN_DEVICE`, the Wi-Fi HAL links a fallback library | `frameworks/opt/net/wifi/libwifi_hal/Android.mk` | Right for a mainline driver. Extras such as link statistics are missing |
| F5 | `wpa_supplicant` and `hostapd` build without a private library if none is named | their `Android.mk` | Plain nl80211 |
| F6 | The Wi-Fi HAL can load a kernel module by itself (`WIFI_DRIVER_MODULE_PATH`) | `libwifi_hal/wifi_hal_common.cpp` | Possible, but our driver loads at boot |
| F7 | The stock vibrator module writes `state`, `duration`, `activate` to `/sys/class/leds/vibrator` and gives up if `state` is missing | `hardware/libhardware/modules/vibrator/vibrator.c` | One attribute in our own driver, and the stock HAL works (K3) |
| F8 | Radio code does not look for a modem if the device has no mobile network | `RIL.java`, `getRadioProxy: Not calling getService(): wifi-only` | An overlay without the `mobile` network keeps it quiet while the phone apps stay (10) |
| F9 | With a modem network but no radio HAL, it would ask again every 4 seconds | same file | Avoid |
| F10 | `handheld_core_hardware.xml` promises a camera, a compass and location | `frameworks/native/data/etc` | Own feature file, otherwise apps expect them |
| F11 | `libion` knows both the old and the 4.12+ interface | `system/core/libion/ion.c` | Works with our ION |
| F12 | SurfaceFlinger draws with OpenGL ES 2.0 | `RenderEngine.cpp` | Enough on a Mali-400 |
| F13 | A framebuffer fallback for the composer exists (`HWC2OnFbAdapter`) | `hardware/interfaces/graphics/composer/2.1/utils` | Emergency exit only; needs its own gralloc |
| F14 | The charging screen and recovery draw through DRM if there is one, else framebuffer | `bootable/recovery/minui/graphics.cpp` | Works with K1. TWRP has to be tested again |
| F15 | The media service loads a plugin named `libstagefrighthw.so` | `frameworks/av/media/libstagefright/omx/OMXMaster.cpp` | Our video wrapper needs no patch |
| F16 | vold mounts exFAT with the kernel driver `exfat` | `system/vold/fs/Exfat.cpp` | SD cards work without FUSE |
| F17 | Permissive mode is only possible in debuggable builds | `system/core/init/Android.bp` | `userdebug` (D8) |
| F18 | The stock USB rules expect an `mtp.gs0` kernel function, but Android 9's MTP uses FunctionFS | `init.usb.configfs.rc`, `frameworks/av/media/mtp/MtpDescriptors.h` | Own USB rules with `sys.usb.configfs=2` |
| F19 | A device can replace the boot image step (`BOARD_CUSTOM_BOOTIMG_MK`) and add a kernel option file (`TARGET_KERNEL_ADDITIONAL_CONFIG`) | `build/core/Makefile`, `vendor/lineage/build/tasks/kernel.mk` | Our boot image needs no patch |
| F20 | `gatekeeperd` has a software version; Keymaster 3.0 and 4.0 have default services | `system/core/gatekeeperd`, `hardware/interfaces/keymaster` | Screen lock without closed code |
| F21 | The product base brings the app `Camera2`, the Lineage set `AudioFX`, `LiveWallpapersPicker` and others | `generic_no_telephony.mk`, `common_mobile.mk` | Camera2 is left out, as there is no camera |
| F22 | AOSP 9's `libdrm` is 2.4.75 | `external/libdrm/configure.ac` | Too old: Mesa 21.1 wants at least 2.4.81, the newer composer 2.4.97 |
| F23 | AOSP 9's `drm_hwcomposer` is from February 2018 and expects the buffers of the old `drm_gralloc` | `external/drm_hwcomposer/platformdrmgeneric.cpp` | Does not fit `gbm_gralloc`; we take android-x86's Pie branch |
| F24 | AOSP 9's Mesa is 17.0.4 and has no Lima | `external/mesa3d` | Our own Mesa, as planned |

Revisions read: build 1bfc37a, system_core 976019d, frameworks_native 38be48f, frameworks_av eac6eea, frameworks_opt_telephony 22600b7, frameworks_opt_net_wifi 7e910fa, hardware_interfaces 247f33d, hardware_libhardware 62c6aa9, system_bt 11d8f2f, system_netd 02458b0, system_vold 0ff3b95, vendor_lineage 64ab602, bootable_recovery 3492c6b.
