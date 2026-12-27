# Decisions

## Yours (2026-12-27)

| # | Question | Decision |
|---|---|---|
| O1 | Base | Clean trees. The old lineage-16.0 trees are only looked at |
| O2 | AOSP patches | None if possible |
| O3 | HALs of our own | In `hardware/sprd/sc7727s-common` |
| O4 | Screen | **Write a DRM/KMS driver first**, then stock-style drm_hwcomposer and Mesa |
| O5 | Video | **Spreadtrum's closed libraries from the start** |
| O6 | No modem | Android still presents itself **as a phone, without service** |
| O7 | Build machine | The NAS (distrobox) |
| O8 | HAL repository | A new one, `android_hardware_sprd_sc7727s-common`. The old `hardware/sprd` is not synced |
| O9 | Branch | `lineage-16.0-4.19` in every tree; the old `lineage-16.0` stays |
| O10 | SELinux | **Permissive is fine for good** |
| O11 | Recovery | Your TWRP on 4.19. The ROM builds no recovery of its own |
| O12 | Must work in the first release | Hardware video, hotspot, USB tethering, on top of the basics |
| O13 | Google apps | No |
| O14 | FM radio | Not needed |
| O15 | Apps | The normal LineageOS set |
| O16 | Encryption | Off and not offered |
| O17 | Test phone | Phone B only, phone A later |
| O18 | This plan | Zip for the NAS, and on GitHub |
| O19 | Platform and hardware name | **`sc8830` is kept** (`TARGET_BOARD_PLATFORM`, `ro.hardware`, `init.sc8830.rc`, `lights.sc8830.so` and so on). Only the folder and repository are called `sc7727s-common`. The same name as in TWRP and the old ROM |
| O20 | New repositories | `android_hardware_sprd_sc7727s-common` and `android_external_mesa3d` may be created |

Still valid from the kernel project: no changes to regular kernel files outside drivers unless unavoidable; SoC code is named SPRD, never after the phone; every part is tested before it counts as done; GitHub is pushed only when you ask.

## Mine (say so if you want one changed)

| # | Decision | Why |
|---|---|---|
| D2 | No separate vendor partition, no full Treble. Vendor files in `/system/vendor` | The phone has none, and system has 1040 MiB in all |
| D3 | `PRODUCT_SHIPPING_API_LEVEL` stays unset | If it said 19, Android would switch its network counting (eBPF) off, and this kernel has no other. See 03 |
| D4 | `TARGET_USES_64_BIT_BINDER := true` | Kernel 4.19 has nothing else |
| D5 | Same kernel branch for ROM and TWRP (`android-4.19`), Android's options in an extra file `sprd_android.config` | One kernel to maintain, TWRP is not disturbed |
| D6 | Kernel built inside the ROM build with Android's own GCC 4.9 | Checked: builds and boots, see 16 |
| D7 | Mesa 21.1.8 | Checked: the last version with `Android.mk` files for Lima; 21.2 removed them. See 06 |
| D11 | Our own newer copies of `libdrm` and `drm_hwcomposer` in `sc7727s-common`, in place of AOSP's | AOSP 9's are too old for this Mesa and this gralloc (F22, F23) |
| D8 | `userdebug` builds only | Permissive (O10) is impossible in a `user` build: init ignores the setting there |
| D9 | Only the hardware video libraries. Sound formats are decoded by Android | The closed AAC and MP3 libraries bring nothing but text relocations |
| D10 | Go settings for low memory, although the app set is the normal one (O15) | 459 MB are usable. Without them, apps would be closed constantly |

## Where the starting assumptions did not hold

1. **"We can use Lima":** yes, but Lima only draws. **Showing** the picture needs a KMS driver, and our screen driver is a framebuffer. This is the biggest task in the plan (K1).
2. **"The VPU firmware file":** there is none. The codec is programmed directly by five closed *libraries*, `libomx_*_hw_sprd.so`. The firmware-only rule therefore gets one exception.
3. **"Almost everything works already":** as Linux drivers, yes. Still missing for Android: KMS, headphone detection, several kernel options, and small HALs for sound, lights and sensors, which AOSP does not have for this kind of interface.
4. **Hotspot:** the stock files have a separate firmware for hotspot mode. The mainline Wi-Fi driver loads only one firmware. It has to be tested early (09).
