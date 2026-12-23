# Samsung Galaxy J1 3G (SM-J100H, j13g) • LineageOS 14.1

Experimental Android 7.1.2 device configuration for the Spreadtrum SC7727S.
The product is `lineage_j13g-userdebug`. Other J1 models, including LTE,
Ace and Mini variants, use different hardware.

## Build from a LineageOS source root

Use a Linux build environment for Nougat with JDK 8, Python 2 for the
legacy build tools, Python 3 for repo and verify.py, bc, and the usual
Android build dependencies. Use a case-sensitive filesystem. Start with
a clean cm-14.1 checkout. For a new checkout run the following first.

```sh
repo init -u https://github.com/LineageOS/android.git -b cm-14.1
```

Extract the source archive at the Android root. Its top-level directory
is `device/`. The local manifest manages the dependencies only. Keep the
supplied tree at `device/samsung/j13g`. Remove overlapping Core Prime local
manifest entries before syncing.

```sh
mkdir -p .repo/local_manifests
cp device/samsung/j13g/j13g.xml .repo/local_manifests/
repo sync -c -j4
bash device/samsung/j13g/apply-patches.sh
python3 device/samsung/j13g/verify.py
source build/envsetup.sh
lunch lineage_j13g-userdebug
mka bacon
```

The expected output directory is `out/target/product/j13g/`. For a quicker
bring-up build use `mka bootimage recoveryimage` after lunch. The source
archive contains no firmware, kernel binary or flashable image.

## Testing the storage, camera and charging changes

This revision includes the earlier camera access changes. When updating an
existing checkout, rerun apply-patches.sh and verify.py. Use a fresh output
directory or run `mka installclean` after lunch before rebuilding with
`mka bacon`. Include both boot and system from the new build.

* Legacy Samsung sdcardfs rejects the Android 7.1 mount parameters. Use FUSE.
  Check `adb shell getprop persist.sys.sdcardfs` for a user override. A value
  of force_on takes precedence over the new default.
* The selected hardware/sprd scx15 rule moved libion_sprd.so away after
  linking gralloc against it. Keep the original and provide libion.so as
  a relative symlink. Verify both names in the built system/lib directory.
* Disable the dither path which checks a missing GPU frequency node. Leave
  HWC enabled. Measure scrolling performance after storage works again.
* The kernel patch gives the wireless and power-sharing supplies valid
  type names and checks the type index. It does not force the plugged state
  or alter charge limits. The missing charging indication needs on-device
  confirmation.

With the phone connected to USB, open Files, try both cameras and toggle
the torch. Run `bash device/samsung/j13g/collect-j13g.sh` on the host.
Keep the cable still for the ten-second power sample. Check the report for
private information before sharing. The report compares Android battery
state with the kernel's online and charging signals.

## Changes to dependencies

Run the patch script **before** sourcing envsetup. It checks all five
repositories first, skips applied patches and leaves changes uncommitted.
Inspect local changes before resyncing these projects.

* scx30g-common supplies the SC7730SRIL Java class, common product and
  fstab package name. Its Android.mk restricts the fstab implementation
  to core33g, so this tree supplies its own module. The patch stops the
  shared vendorsetup script from automatically running git am when this
  J1 tree is present. The patch script applies its RIL socket change to
  frameworks/opt/telephony explicitly.
* scx35-common supplies the HAL configuration, init library and Spreadtrum
  dtbToolCM. Its patch enables J1 modules, prevents the fallback to SM-G531H,
  retains SIM detection, selects named partition labels and avoids shared
  insecure ADB defaults. It also normalizes CRLF in four policy files.
* The kernel patch removes a recursive Mali Kconfig choice which left
  CONFIG_MALI_VER_R4P1 unset. The kernel builds Mali in. The separate
  dt.img contains rev00, rev00_4Gb, rev01 and rev02.
* The hardware/sprd URL in the original manifest returned 404. The manifest
  pins the GalaxyGrandPrime fork at Remilia's c725bf4, including the RIL
  and GPS shims. Use a full history for this project if a shallow sync
  cannot resolve the pinned parent commit.

## Before testing on hardware

Confirm the exact model and keep a known working recovery, stock firmware
and a backup of EFS and personal data. In a recovery with adb shell and
blockdev available, run this read-only check from the source root.

```sh
bash device/samsung/j13g/check-partitions.sh
```

This checks named block devices and reports undersized partitions. It cannot
verify the bootloader, kernel offsets, filesystem contents or image safety.
Stop if required labels or limits disagree with the phone. The cm-14.1
reference lists 1,080,033,280 bytes for system and 2,428,502,016 for userdata.
The newer J1 tree lists 1,090,519,040 and 2,445,279,232. This port uses
the smaller values. Confirm the encryption footer space separately before
creating a userdata image. The prodnv and HIDDEN entries are optional.

A tester reported Android booting and Bluetooth working on the earlier branch. This revision still needs a full ROM build and a hardware test. Check recovery mounts,
display and touch first. Then test SIM detection, calls and data, audio,
cameras, Wi-Fi, Bluetooth, GPS, sensors, charging and suspend. Review
logcat, kernel messages and SELinux denials. Treat the inherited radio and
audio tuning and estimated battery currents as starting values.

## Sources

* [Core Prime base](https://github.com/remilia15/android_device_samsung_core33g/tree/cm-14.1)
  at f256dd5 for sc8830 init, USB, ueventd, RIL and product structure.
* [NotNoelChannel J1](https://github.com/NotNoelChannel/android_device_samsung_j13g/tree/cm-14.1)
  at c81bddc for the Nougat board, media and product files, plus the
  [J1 kernel](https://github.com/NotNoelChannel/android_kernel_samsung_j13g/tree/cm-14.1).
* [lineage-j13g](https://github.com/lineage-j13g/android_device_samsung_j13g/tree/lineage-16.0)
  at 2b9c77b for input maps, power profile, by-name contexts and boot layout.
* [unlegacy-devices J1 blobs](https://github.com/unlegacy-devices/android_vendor_samsung_j13g/tree/cm-14.1)
  provide the device-specific camera, sensors, Mali and wireless files.
  The shared scx30g vendor tree provides radio, GPS and codecs. The larger
  NotNoelChannel blob set overlaps those files. Do not layer both vendor
  sets together. The older j13g-2 repository targets cm-13.0.

## Validation scope

The cm-14.1 product import and check-all-products macros resolved the J1
with the shared trees. All 45 vendor copy sources were present. The normal
and recovery SELinux policies compiled with checkpolicy at policy version 30.
The ARM EABI 4.8 build produced zImage, both modules and all four DTBs.
Legacy kernel warnings remain, including a missing Mali version metadata
lookup during the out-of-tree build. Boot and recovery packaging was checked
using the compiled kernel and a **test ramdisk**. The resulting headers
used 2048-byte pages, kernel offset 0x8000, ramdisk offset 0x01000000 and
tags offset 0x100. These checks do not establish bootability.
