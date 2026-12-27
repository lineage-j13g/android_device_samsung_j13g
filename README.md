# device/samsung/j13g

LineageOS 16.0 (Android 9) for the Samsung Galaxy J1 3G, SM-J100H, on Linux 4.19. Written new, not based on the old 3.10 trees. No patches to AOSP.

**Status: first build.** The goal is that Android starts and answers ADB. There is no picture, sound or network yet, and it has not run on a phone.

**Calls do not work, emergency calls included.** Neither do the camera and GPS.

## Needs

| Path | Repository | Branch |
|---|---|---|
| `device/samsung/j13g` | `android_device_samsung_j13g` | `lineage-16.0-4.19` |
| `hardware/sprd/sc7727s-common` | `android_hardware_sprd_sc7727s-common` | `lineage-16.0-4.19` |
| `kernel/samsung/j13g` | `android_kernel_samsung_j13g` | `android-4.19` |

The old `hardware/sprd` and `device/samsung/scx35-common` must not be there: their modules have the same names.

Copy `j13g.xml` to `.repo/local_manifests/`, run `repo sync`, then:

```
source build/envsetup.sh
export WITH_ADB_INSECURE=true SC7727S_BOOTLOG=true
lunch lineage_j13g-userdebug
mka bacon
```

The two exports are for test builds only: ADB without asking, and logs in `/data/bootlog`.

The computer needs `bison`, `flex`, `bc`, `libssl-dev`, `xz-utils` and Python 2, besides what LineageOS 16.0 asks for.

## Recovery

The zip never touches RECOVERY; the phone keeps its TWRP. See `rootdir/recovery.fstab`.
