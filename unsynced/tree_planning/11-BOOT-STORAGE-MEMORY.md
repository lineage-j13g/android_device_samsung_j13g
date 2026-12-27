# Boot, storage, memory

## What the boot loader (S-Boot) demands

| Fact | Consequence |
|---|---|
| It ignores the command line in the image | Everything goes into the kernel's built-in one (K2) |
| It needs a separate device tree part with entries it recognises | Boot image rule with `dtbtool`, four board variants, room of 8 KB in each tree |
| **It freezes if the ramdisk is small** (seen on the phone with the 3.18 kernel: 2.2 MB froze, the same one filled up to 6.1 MB started) | Our rule fills the ramdisk with zeros up to 6,119,214 bytes (0x5d5f2e) and refuses to finish if it is smaller. Cause unknown |
| It wants `SEANDROIDENFORCE` at the end | Appended |
| Boot and recovery partitions have 16 MiB | Kernel 3.9 MB + ramdisk 6.1 MB: enough |

Rule: `sc7727s-common/bootimg/bootimg.mk` through `BOARD_CUSTOM_BOOTIMG_MK`. No change to AOSP. A script opens the finished image again and checks all of this.

## Partitions

| Partition | Size | Use |
|---|---|---|
| `KERNEL` | 16 MiB | ROM's boot image |
| `RECOVERY` | 16 MiB | TWRP, not touched by the ROM |
| `system` | 1040 MiB | ext4, with `/system/vendor` |
| `CSC` | 200 MiB | `/cache` |
| `userdata` | rest | f2fs or ext4, see below |
| `efs` | 20 MiB | Mounted **read-only**, for the two addresses |
| `prodnv`, `MODEM*`, `wfixnv*`, `wruntimenv*`, `PARAM`, `SBOOT*` | | **Never mounted, never written** |

Path: `/dev/block/platform/sprd-sdhci.3/by-name/`. Sizes are read from phone B in P0 before they go into `BoardConfig.mk`.

`/data`: ext4 first. f2fs is in the kernel and suits flash memory better; it is compared in P10 and changed only if it is measurably faster and TWRP can handle it.

SD card: as removable storage through vold, vfat and exFAT.

## init

* `init.sc7727s.rc`: modules, permissions of our device nodes, zram, module order.
* `init.sc7727s.usb.rc`: USB modes.
* `init.j13g.rc`: this board only.
* `ueventd.sc7727s.rc`: owners of `/dev/dri/*`, `/dev/snd/*`, `/dev/sprd_vsp`, IIO, LEDs.
* Everything is started by HAL files in `/vendor/etc/init`, not by scripts.

Modules are loaded by init in a fixed order (GPU, sound, Wi-Fi, Bluetooth, video). What Android always needs can be built in instead; decided in P3.

## SELinux (O10)

Permissive for good is your decision. We still label our own devices and files and write rules for our own services, because it costs little and keeps the log readable. There is no phase "enforcing" and it is not a condition for the release.

What it means: apps are still separated from each other by Linux user accounts, but the second wall is missing. Some banking apps refuse such a system.

## 512 MB of memory

459 MB are usable by Linux. The app set is the normal one (O15), so the rest has to be thrifty:

| Measure | Value to start with |
|---|---|
| Low-memory mode | `ro.config.low_ram=true` through `go_defaults_512.mk` |
| Compressed memory | zram 384 MB, LZ4 |
| Killing apps | `lmkd` by memory pressure |
| Java heap | 128 MB normal, 256 MB large, from the Go settings; to be measured |
| Apps prepared in the build | yes, saves memory and a slow first start, costs space |
| Boot animation | half resolution |
| Debug information in Java code | off |

**Space on system.** The old full build used 929 of 1040 MB. The new one has fewer closed files, but adds Mesa. Limit: 980 MB, checked in every build. If it does not fit, languages and duplicate media formats go first, then we talk about apps.

What low-memory mode switches off: picture-in-picture, work profiles, split screen. That is intended.

## Sleep

Suspend-to-idle, about 89 mA. A full battery (1850 mAh by the data sheet) lasts under a day like this, even unused. Better values need deep sleep, which is not proven. You did not make standby time a condition for the release.
