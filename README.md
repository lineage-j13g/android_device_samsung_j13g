# Samsung Galaxy J1 3G (SM-J100H) on LineageOS 17.1 with EROFS

This device tree targets j13g and j13gxx, including the dual-SIM SM-J100H/DS. It uses the J1 Linux 3.10.108 kernel and GCC 4.7 with Android 10 platform support from the Galaxy Tab E 3G port.

The product uses Android Go settings for 512 MiB of RAM and standard Trebuchet with Quickstep Recents. AudioFX and LockClock are omitted. `BoardConfig.mk` uses the stock partition sizes of 1,040 MiB for system, 2,332 MiB for userdata, and 200 MiB for cache. Android 10 first-stage init mounts `/system` as EROFS with LZ4 compression and security xattrs. `/data` and `/cache` use ext4. The bootloader expects a 2 KiB page size, a 0x100 tags offset, and a separate Spreadtrum DT image.

## Build

On a Linux x86-64 Android build host with the LineageOS 17.1 host packages and at least 150 GB free, run the following from the intended Android source root.

```bash
repo init -u https://github.com/LineageOS/android.git \
  -b c7b3d4b65b79e2e0d6a891547ad138e1fcdafb56 \
  --manifest-upstream-branch lineage-17.1 --depth=1 --no-clone-bundle
mkdir -p .repo/local_manifests
curl -fsSL https://raw.githubusercontent.com/lineage-j13g/android_device_samsung_j13g/lineage-17.1-erofs/j13g.xml \
  -o .repo/local_manifests/j13g.xml
repo sync -c -j8 --fail-fast

device/samsung/j13g/apply-patches.sh
source build/envsetup.sh
lunch lineage_j13g-userdebug
m bootimage recoveryimage systemimage
mka bacon
```

For an existing checkout, refresh `.repo/local_manifests/j13g.xml` from the URL above before syncing. The patch script prepares `external/erofs-utils/Android.bp` for Android 10 and can be rerun after an interrupted build.

Use the full OTA to install or update this branch. Recovery replaces the system image at the block level. The mounted filesystem is immutable, so the OTA skips `addon.d` restoration. Include any system-file customizations in the image before building it. Returning to the ext4 branch also requires its full OTA and matching boot image.

The vendor tree includes a mix of shared SCX35 libraries and SM-J100H camera, sensor, radio/Wi-Fi and audio calibration files. Use the existing two-source extraction script only if the pre-extracted files need to be regenerated.

This EROFS variant is experimental. Verify the complete ROM build, the recovery installation, and first-stage mounting on the device before using it as a daily build.
