# Samsung Galaxy J1 3G (SM-J100H) on LineageOS 18.1

This device tree targets j13g and j13gxx, including the dual-SIM SM-J100H/DS. It uses the J1 Linux 3.10.108 kernel (branch `lineage-18.1`: the 17.1 kernel plus the EROFS backport, getrandom and memfd_create) built with GCC 4.7, with Android 11 platform support from the Galaxy Tab E 3G (gtel3g) lineage-18.1 port.

The product uses Android Go settings for 512 MiB of RAM and standard Trebuchet with Quickstep Recents. AudioFX and LockClock are omitted. `BoardConfig.mk` uses the stock partition sizes of 1,040 MiB for system, 2,332 MiB for userdata, and 200 MiB for cache. The bootloader expects a 2 KiB page size, a 0x100 tags offset, and a separate Spreadtrum DT image.

## System image: EROFS by default

Android 11 with full dexpreopt does not fit the 1,040 MiB system partition as ext4, so `/system` is a read-only LZ4HC EROFS image by default. First-stage init mounts it and switches root to it. `patches/build_make` teaches the Android 11 release tools to build it with `mkfs.erofs` from AOSP `external/erofs-utils`, which the local manifest adds.

Install and update with the full OTA. Recovery writes the whole system image, and the OTA skips `addon.d` restoration, because files cannot be put back into the compressed image. Build any system changes into the image.

To build ext4 instead, set `J13G_SYSTEM_EROFS=false`. Only the boot image and system_server are then compiled ahead of time; apps are compiled on the phone, so the first boot takes longer. `fstab.sc8830` has an entry for each type.

## Build

On a Linux x86-64 Android build host with the LineageOS 18.1 host packages and at least 200 GB free, run the following from the intended Android source root.

```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1 --depth=1 --no-clone-bundle
mkdir -p .repo/local_manifests
curl -fsSL https://raw.githubusercontent.com/lineage-j13g/android_device_samsung_j13g/lineage-18.1/j13g.xml \
  -o .repo/local_manifests/j13g.xml
repo sync -c -j8 --fail-fast

device/samsung/j13g/apply-patches.sh
source build/envsetup.sh
lunch lineage_j13g-userdebug
mka bacon
```

`apply-patches.sh` patches build/make (EROFS), frameworks/base (Watchdog does not dump the graphics HALs), frameworks/av (AudioFlinger null check), frameworks/native (SensorService HMAC key fallback), system/core (recovery reboot without a bootloader message, alignment fixup), external/wpa_supplicant_8 (no PMF for the BCM4343), packages/apps/Snap (HAL1 camera fixes) and hardware/broadcom/wlan (vendor multicast group optional on 3.10), and prepares external/erofs-utils for Android 11. Patches that are already applied are skipped.

The vendor tree includes a mix of shared SCX35 libraries and SM-J100H camera, sensor, radio/Wi-Fi and audio calibration files. Use the existing two-source extraction script only if the pre-extracted files need to be regenerated.

This is an experimental bring-up. The 18.1 build, the EROFS system image on the phone, and the phone hardware on Android 11 remain to be verified.
