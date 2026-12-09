# Device configuration for Samsung Galaxy J1 3G (SM-J100H, j13g): LineageOS 16.0

Basic   | Spec sheet
-------:|:-------------------------
CPU     | Quad-core 1.2 GHz Cortex-A7
Chipset | Spreadtrum SC7727S (sc8830 / scx35 family)
GPU     | Mali-400 MP2
Memory  | 512 MB
Shipped Android version | 4.4.4 (TouchWiz)
Storage | 4 GB eMMC
MicroSD | Yes (sprd-sdhci.0)
Battery | 1850 mAh Li-Ion (removable)
Display | 480 x 800, 4.3" (hdpi, 240 dpi)
Rear camera  | 5 MP
Front camera | 2 MP
SIM     | single or dual (J100H/DS); `/proc/simslot_count` decides at boot

The tree was reworked from the gtel3g (SM-T561) lineage-16.0 tree, following the
source-porting blueprint. It is paired with the **3.10.17** j13g kernel
(Samsung J100H source + Android 9 backports from gtel3g, branch
`lineage-16.0` of `lineage-j13g/android_kernel_samsung_j13g`), which boots
the ROM on the phone. The earlier 3.18.140 ACK port (branch
`lineage-16.0-3.18`) is no longer used.

## What changed from gtel3g

* **Identity:** files and products renamed to j13g (`lineage_j13g`, `j13g.mk`,
  `j13g-ril.rc`); model SM-J100H; OTA assert `SM-J100H,j13g,j13gxx`. The
  shared init (`scx35-common/init/init_sec.cpp`) detects J100H bootloaders and
  sets dual-SIM properties from `/proc/simslot_count`.
* **Board:**
  * `TARGET_BOOTLOADER_BOARD_NAME := SC7727S`;
  * J1 partition sizes;
  * kernel `kernel/samsung/j13g` with `cyanogenmod_j13g_defconfig`, built
    with **GCC 4.7** (`arm-eabi-4.7`; 4.8/4.9 builds die at the first
    printk);
  * tags offset 0x100;
  * recovery pixel format `RGBX_8888` (sprdfb scans R,G,B,A byte order).
* **Android Go:**
  * `go_defaults_512.mk`, `ro.config.low_ram=true`, `MALLOC_SVELTE`;
  * 384 MB zram swap (LZO; see *Performance* below);
  * low-RAM recents;
  * single user.
  * scx35-common opt-outs: `SCX35_LOW_RAM` drops the tablet dalvik heap and
    `low_ram=false`; `TARGET_SCX35_LOW_RAM` drops the `speed` compiler
    filters.
* **Phone, not tablet:**
  * 240 dpi; `PRODUCT_CHARACTERISTICS := phone`; hdpi AAPT; 480x800 boot
    animation;
  * sw600dp Snap overlay removed; tablet-only audio volume alias patch
    removed.
* **Input:** device names of the j13g kernel (checked on 3.10).
  * `sec_touchscreen` (touchkeys: RECENT 254, BACK 158) with an IDC;
  * `sci-keypad` (volume, HOME, POWER);
  * `headset-keyboard`.
  * `config_deviceHardwareKeys` (Home, Back, App switch).
  * The kernel's `/sys/class/input/nav_keys_disabled` backs the Lineage
    key-disabler HAL.
* **Storage:**
  * `fstab.sc8830` uses by-name paths with the J1 names: `system`,
    `userdata`, `CSC`→/cache, `efs`, `prodnv`, `KERNEL`, `RECOVERY`;
  * `HIDDEN`→/preload as recovery-only;
  * ext4 or f2fs on data and cache;
  * vold for the SD slot (`sprd-sdhci.0`) and USB OTG (`f5116000.usb`).
* **SELinux:**
  * `sepolicy/file_contexts` labels the J1 partitions by name.
  * scx35-common's SM-T561 `mmcblk0pN` labels are disabled with
    `TARGET_SCX35_DEVICE_BLOCK_LABELS := true` (they now live in
    `scx35-common/sepolicy/block-t561`).
  * The `dynamic_pclk` label is added for the DT framebuffer path
    (`f5122000.fb`).
* **HALs:** `configs/manifest.xml` also declares sensors 1.0 (hwbinder) and
  lights 2.0 (passthrough). scx35-common builds both, but declares neither.
* **Overlays:**
  * no auto-brightness (no light sensor), no navigation bar;
  * power profile at 768/1000/1200 MHz with a 1850 mAh battery.
* **Proprietary files:** a hybrid of two lists. `extract-files.sh` takes two
  sources.
  * `proprietary-files.txt`: shared scx35 userspace from an SM-T561 system
    (the Pie-tested gtel3g blobs: Mali, codecs, RIL, GPS).
  * `proprietary-files-j13g.txt`: J1 hardware from an SM-J100H system
    (camera HAL + ISP, K2HH/CM36672P sensors HAL, BCM43430A1 Wi-Fi/BT
    firmware and NVRAM, audio calibration). `SCX35_DEVICE_AUDIO_CONFIGS`
    keeps scx35-common from installing the T561 audio XMLs.

## Performance on 512 MB RAM / 4 GB eMMC

* **Swap:** `fstab.sc8830` sizes zram0 at 384 MB (`zramsize=`) and
  `init.j13g.rc` runs `swapon_all`. Before this, nothing enabled swap.
  swappiness 100, page-cluster 0 (no readahead from zram).
* **Kernel** (`cyanogenmod_j13g_defconfig`): kswapd may swap again
  (`KSWAPD_NOSWAP` off); Samsung's per-context-switch/timer debug logging
  off; no `KALLSYMS_ALL`/`SLUB_DEBUG`.
* **KSM:** `ro.config.ksm.support=true` (scx35-common scans 100 pages
  every 500 ms).
* **Writeback/I/O:** dirty_ratio 15 / background 5, CFQ without idling on
  the eMMC, 128 KB readahead (512 KB on the SD card).
* **Android Go:** `go_defaults_512.mk`, low-RAM recents, quicken dexopt,
  `MALLOC_SVELTE`, single user.
* **Smaller system image:** no debug ART runtime
  (`PRODUCT_ART_TARGET_INCLUDE_DEBUG_BUILD := false`), stripped Java debug
  info, half-resolution boot animation.
* **Slim app set** (`slim/Android.mk`, on by default; `J13G_SLIM := false`
  keeps Lineage's): TrebuchetGo instead of TrebuchetQuickStep; no AudioFX,
  live wallpaper picker or LockClock.
* Build **userdebug**, not eng. eng builds are debuggable and log more, and
  are noticeably slower on this phone.

## Building

```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-16.0
mkdir -p .repo/local_manifests
cat > .repo/local_manifests/j13g.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <remote name="j13g" fetch="https://github.com/lineage-j13g" />
  <remote name="omni" fetch="https://github.com/omnirom" />
  <project name="android_device_samsung_j13g" path="device/samsung/j13g" remote="j13g" revision="lineage-16.0" />
  <project name="android_device_samsung_scx35-common" path="device/samsung/scx35-common" remote="j13g" revision="lineage-16.0" />
  <project name="android_vendor_samsung_j13g" path="vendor/samsung/j13g" remote="j13g" revision="lineage-16.0" />
  <project name="android_kernel_samsung_j13g" path="kernel/samsung/j13g" remote="j13g" revision="lineage-16.0-3.10.108" />
  <project name="android_hardware_sprd" path="hardware/sprd" remote="j13g" revision="lineage-16.0" />
  <!-- GCC 4.7 for the 3.10 kernel (TARGET_KERNEL_CROSS_COMPILE_PREFIX := arm-eabi-) -->
  <project name="android_prebuilts_gcc_linux-x86_arm_arm-eabi-4.7" path="prebuilts/gcc/linux-x86/arm/arm-eabi-4.7" remote="omni" revision="android-5.1" clone-depth="1" />
</manifest>
EOF
repo sync -c -j8

# vendor/samsung/j13g is included pre-extracted; to regenerate it:
cd device/samsung/j13g
./extract-files.sh /path/to/sm-t561-system /path/to/sm-j100h-system
cd -

source build/envsetup.sh            # applies patches/ via apply-patches.sh
lunch lineage_j13g-userdebug       # not -eng
mka bacon
```

## Open items

* `vendor/firmware/vbc_eq` (audio EQ) is the T561's; the cm-13.0 J1 dump has
  none.
* No J1 counterpart of gtel3g's T561 camera binary patch (forcing two DCAM
  preview buffers). Test the J1 camera HAL on Pie and patch if previews stall.
* `BUILD_FINGERPRINT`: the PDA (J100HXXU0AQA2) is real; the product name and
  build ID are inferred.
* Power-profile currents are carried over from the SM-T561.
* `prodnv` and `HIDDEN` partition names are unverified (marked `nofail`).
* Wi-Fi (bcmdhd/SDIO) could not be tested in QEMU.
