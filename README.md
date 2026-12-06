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
source-porting blueprint. It is paired with the **3.18.140** j13g kernel
(ACK android-3.18 port, branch `lineage-16.0-3.18`). It has not been compiled
as a ROM yet; this is the source-ready stage.

## What changed from gtel3g

* **Identity:** files and products renamed to j13g (`lineage_j13g`, `j13g.mk`,
  `j13g-ril.rc`); model SM-J100H; OTA assert `SM-J100H,j13g,j13gxx`. The
  shared init (`scx35-common/init/init_sec.cpp`) detects J100H bootloaders and
  sets dual-SIM properties from `/proc/simslot_count`.
* **Board:**
  * `TARGET_BOOTLOADER_BOARD_NAME := SC7727S`;
  * J1 partition sizes;
  * kernel `kernel/samsung/j13g` with `j13g_defconfig` (3.18) and
    `console=ttyS1,115200n8`;
  * tags offset 0x100;
  * recovery pixel format `BGRA_8888`.
* **Android Go:**
  * `go_defaults_512.mk`, `ro.config.low_ram=true`, `MALLOC_SVELTE`;
  * 384 MB lz4 zram (`init.j13g.rc`);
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
* **Input:** 3.18 device names.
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
  * The `dynamic_pclk` label is added for the 3.18 framebuffer path.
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

## Building

```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-16.0
mkdir -p .repo/local_manifests
cp j13g.xml .repo/local_manifests/   # see the delivery bundle
repo sync -c -j8

# vendor/samsung/j13g is included pre-extracted; to regenerate it:
cd device/samsung/j13g
./extract-files.sh /path/to/sm-t561-system /path/to/sm-j100h-system
cd -

source build/envsetup.sh            # applies patches/ via apply-patches.sh
lunch lineage_j13g-userdebug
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
