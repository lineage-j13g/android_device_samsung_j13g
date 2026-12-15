# Samsung Galaxy J1 3G (SM-J100H) on LineageOS 19.1

This device tree targets j13g and j13gxx, including the dual-SIM SM-J100H/DS, on LineageOS 19.1 (Android 12L). It carries the platform changes of the SM-T560 (gtelwifi) LineageOS 19.1 Preview 2 port, which runs Android 12L on the same SC7730 platform and the same Linux 3.10.108 base.

## What comes from where

| Project | Branch | Contents |
|---|---|---|
| `device/samsung/j13g` | `lineage-19.1` | This tree, including every platform patch the port needs (`patches/`) |
| `device/samsung/scx35-common` | `lineage-19.1` | J1 lineage-17.1 tree merged with the SM-T560 Preview 2 scx35-common changes |
| `hardware/sprd` | `lineage-19.1` | J1 lineage-17.1 tree merged with the Preview 2 hardware/sprd changes |
| `kernel/samsung/j13g` | `lineage-19.1` | J1 3.10.108 with the EROFS/LZ4 backport, the Preview 2 Android 12 interfaces (binder security contexts, MFP) and the newer syscalls (seccomp with TSYNC, sched_setattr/getattr, getrandom, memfd_create, execveat, membarrier, mlock2, copy_file_range, preadv2/pwritev2, pkeys, statx, close_range, openat2, faccessat2) |
| `vendor/samsung/j13g` | `lineage-19.1` | lineage-17.1 + libmorpho_easy_hdr without its text relocation |
| Everything else | LineageOS `lineage-19.1` | Unmodified until `apply-patches.sh` runs |

`apply-patches.sh` applies `patches/` to a plain LineageOS 19.1 checkout: the SM-T560 (gtelwifi) Preview 2 platform patches, the changes from the Preview 2 forks (LineageOS interfaces, Settings, SetupWizard, bpf, libhidl, vold) and the J1 patches. `patches/README.md` lists them. No Preview 2 repository has to be cloned.

## Fitting Android 12 into 1,040 MiB

* `/system` is EROFS with LZ4HC compression by default (`J13G_SYSTEM_EROFS := true`). The fstab lists EROFS first and ext4 second for the same partition, so first-stage init mounts either kind of image.
* `j13g_slim` (`slim/Android.mk`) keeps the command line extras of `vendor/lineage/config/common.mk` (vim, nano, htop, bash, curl, 7z, unrar, zip, ssh, rsync, ntfs-3g) and the second AOSP launcher out of the image. Set `J13G_SLIM := false` to keep them.
* The product uses `common.mk` with a short app list instead of `common_mobile.mk`: no AudioFX, Eleven, Etar, Seedvault or wallet.
* An ext4 build (`J13G_SYSTEM_EROFS=false`) preopts only the boot image and system_server.

The image builder stops the build if the system image is larger than the partition, and it logs the EROFS size.

## Smoothness and memory

* Android Go (`go_defaults_512.mk`): low-RAM mode, profile-based boot image, in-process network stack and tethering. The launcher is the standard Trebuchet with Quickstep recents (the Go variant is disabled for now).
* JIT is back on, with a 16 MiB code cache cap: the kernel now has `memfd_create()`. Apps are verified at first boot and compiled with speed-profile in the background.
* dex2oat uses one core in the background and two for installs.
* The kernel has backported pressure stall information (`/proc/pressure`), so lmkd runs in its normal userspace PSI mode with the Android Go thresholds; the in-kernel lowmemorykiller is no longer built.
* zram: 384 MiB with LZ4 and two compression streams (the 3.18+ zram driver, backported). It is set up from `init.j13g.rc`, because Android 12's `swapon_all` expects zram settings the old driver lacked.
* Cached apps are compacted into zram: the framework falls back to `/proc/PID/reclaim` (per-process reclaim, backported) when `process_madvise()` is missing, and `init.j13g.rc` switches `use_compaction` on after boot.
* The kernel runs at 250 Hz with the deadline I/O scheduler (reads expire after 100 ms, writes after 2.5 s). KSM and the VM tuning from the lineage-17.1 tree are kept.
* Per-UID CPU, frequency and I/O statistics (`/proc/uid_time_in_state`, `/proc/uid_cputime`, `/proc/uid_io`) are available for battery and storage stats.
* Window and transition animations default to 0.5x. Samsung's RTCC reclaimer is disabled in the kernel.

## Build

On an x86-64 Linux host with the Android build packages, at least 250 GB free and 16 GB of RAM (32 GB recommended). In an existing LineageOS 19.1 checkout, skip `repo init` and only add the local manifest:

```bash
mkdir -p ~/lineage-19.1 && cd ~/lineage-19.1
repo init -u https://github.com/LineageOS/android.git -b lineage-19.1 --git-lfs
mkdir -p .repo/local_manifests
curl -fsSL https://raw.githubusercontent.com/lineage-j13g/android_device_samsung_j13g/lineage-19.1/j13g.xml \
  -o .repo/local_manifests/j13g.xml
repo sync -c --no-tags -j4

device/samsung/j13g/apply-patches.sh
source build/envsetup.sh
lunch lineage_j13g-userdebug
m bootimage recoveryimage
m bacon
```

Build the boot and recovery images first: they test the kernel, the dt.img and the boot image layout quickly.

## Install

The ROM needs a TWRP that can write the system partition as a block device. Install the full OTA zip. An EROFS system cannot be updated file by file: there are no incremental OTAs, and addon.d scripts (for example GApps backups) are not restored.

## Optional: f2fs for /data

The kernel carries f2fs from Linux 4.11 (the maintainer's 3.10 backport), and the fstab mounts `/data` as either ext4 or f2fs, so switching is optional and needs a wipe of `/data`. f2fs handles the small random writes Android makes far better than ext4 on this eMMC.

Back up first: this erases apps and internal storage. In recovery, open a shell (`adb shell`) and run:

```sh
umount /data 2>/dev/null
make_f2fs -f /dev/block/platform/sprd-sdhci.3/by-name/userdata
```

Use the plain `make_f2fs` command above, not recovery's "Format data". That formats ext4, and Android's own formatting turns on newer f2fs features (quota, verity) that this f2fs does not know. To go back, use "Format data" in recovery.

Recovery itself mounts `/data` through the first (ext4) entry, so it cannot open an f2fs `/data`. Installing ROM zips does not need it.

## Status

This is an untested port. The kernel compiles with GCC 4.7, and its syscall table was checked in the built image. The Android 12 build, the EROFS mount on the phone and the image size have not been checked yet.

Check first on the phone:

1. That boot reaches first-stage init (S-Boot ramdisk quirk: the ramdisk is padded to 6 MiB with `BOARD_RAMDISK_MIN_SIZE`).
2. That `/system` mounts as EROFS (`mount | grep system`). If it doesn't, build with `J13G_SYSTEM_EROFS=false`.
3. Wi-Fi, RIL (single and dual SIM), audio, camera (HAL1 through the camera2 legacy shim and the AOSP Camera2 app), offline charging (AOSP charger with the health 2.1 HAL) and reboot to recovery.
