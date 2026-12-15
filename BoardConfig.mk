# Copyright (C) 2017 The Lineage Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# J1 partition table differs from the SM-T561's: label by name (sepolicy/)
TARGET_SCX35_DEVICE_BLOCK_LABELS := true

# Inherit from SC8830 platform configuration
-include device/samsung/scx35-common/BoardConfigCommon.mk

# Inherit from the proprietary version
-include vendor/samsung/j13g/BoardConfigVendor.mk

# Telephony / RIL
BOARD_PROVIDES_LIBRIL := true
TARGET_SYSTEM_PROP += device/samsung/j13g/system.prop

# Legacy proprietary service compatibility
TARGET_PROCESS_SDK_VERSION_OVERRIDE += \
    /system/vendor/bin/hw/android.hardware.camera.provider@2.4-service=22 \
    /system/vendor/bin/hw/android.hardware.media.omx@1.0-service=22

# Device-specific VINTF and SELinux policy
DEVICE_MANIFEST_FILE += device/samsung/j13g/configs/manifest.xml

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := SC7727S

# Stock SM-J100H partition layout (4 GB eMMC).
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 1090519040

# Android 12 does not fit the 1,040 MiB system partition as plain ext4 with
# the full app set, so /system is a read-only LZ4HC-compressed EROFS image by
# default (the J1 kernel carries the v5.4 EROFS backport). The fstab lists
# ext4 as a fallback for the same partition. J13G_SYSTEM_EROFS := false
# builds ext4 instead, with boot-image-only dexpreopt (below).
J13G_SYSTEM_EROFS ?= true
ifeq ($(J13G_SYSTEM_EROFS),true)
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
# 4 KiB LZ4HC clusters in the legacy layout read by the 3.10 backport
# (patches/build_make).
BOARD_EROFS_LEGACY_LZ4HC := true
else
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
# Without compression only the boot image and system_server are preopted;
# apps are compiled on the phone (first boot: verify, later: speed-profile).
WITH_DEXPREOPT_BOOT_IMG_AND_SYSTEM_SERVER_ONLY := true
endif
BOARD_USERDATAIMAGE_PARTITION_SIZE := 2445279232
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_FLASH_BLOCK_SIZE := 131072
TARGET_USERIMAGES_USE_EXT4 := true
# make_f2fs and fsck.f2fs for an f2fs /data (optional, see README)
TARGET_USERIMAGES_USE_F2FS := true

# These mount points must exist on the read-only system root.
BOARD_ROOT_EXTRA_FOLDERS := efs productinfo persdata

# Legacy SPRD camera HAL compatibility
TARGET_USES_SPRD_LEGACY_CAMERA_WRAPPER := true
TARGET_SPRD_CAMERA_TORCH_PATH := /sys/class/camera/rear/rear_flash

# Legacy SPRD gralloc camera buffer usage
TARGET_ADDITIONAL_GRALLOC_10_USAGE_BITS := 0x04002400

# WiFi
BOARD_WLAN_DEVICE := bcmdhd
BOARD_WLAN_DEVICE_REV := bcm4343
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
WIFI_DRIVER_FW_PATH_PARAM := "/sys/module/dhd/parameters/firmware_path"
WIFI_DRIVER_FW_PATH_STA := "/vendor/etc/wifi/bcmdhd_sta.bin"
WIFI_DRIVER_FW_PATH_AP := "/vendor/etc/wifi/bcmdhd_apsta.bin"
WIFI_DRIVER_NVRAM_PATH_PARAM := "/sys/module/dhd/parameters/nvram_path"
WIFI_DRIVER_NVRAM_PATH := "/vendor/etc/wifi/nvram_net.txt"
TARGET_NEEDS_NETD_DIRECT_CONNECT_RULE := true

# Samsung J100H Linux 3.10.108 and the GCC 4.7 toolchain used by the J1 tree.
# GCC 4.9 builds die in the first printk; 4.7 is the tested compiler.
TARGET_KERNEL_SOURCE := kernel/samsung/j13g
TARGET_KERNEL_CONFIG := cyanogenmod_j13g_defconfig
TARGET_KERNEL_CLANG_COMPILE := false
TARGET_KERNEL_CROSS_COMPILE_PREFIX := arm-eabi-
KERNEL_TOOLCHAIN := $(abspath prebuilts/gcc/linux-x86/arm/arm-eabi-4.7/bin)

# S-Boot on the J100H froze before the kernel console with the small ROM
# ramdisk; the same ramdisk padded to the recovery ramdisk's size booted
# (see the project notes). Pad the boot ramdisk to 6 MiB.
BOARD_RAMDISK_MIN_SIZE := 6291456

# Boot image layout of the j13g (matches its working recovery image):
# kernel @ +0x8000, ramdisk @ +0x01000000, tags @ +0x100, 2K pages, and a
# Spreadtrum dt.img (scx35-common dtbToolCM; DTBs carry sprd,sc-id 8830/0..3)
# appended with --dt.  S-Boot passes the hardware command line itself.
BOARD_KERNEL_CMDLINE := console=ttyS1,115200n8 androidboot.hardware=sc8830
BOARD_KERNEL_TAGS_OFFSET := 0x00000100

# Resolution (4.3" WVGA)
TARGET_SCREEN_HEIGHT := 800
TARGET_SCREEN_WIDTH := 480

# Assert
TARGET_OTA_ASSERT_DEVICE := SM-J100H,j13g,j13gxx

# Graphics
# SPRD HWC does not request framebuffer dithering (24-bit panel).
# Avoid polling the Mali frequency from the framebuffer post path.
USE_SPRD_DITHER := false

# SPRD graphics compatibility
TARGET_USES_SPRD_HIDL_FB_ZERO_COPY := true
TARGET_SPRD_FORCE_CLIENT_COMPOSITION := true
DEVICE_PRIMARYPLANE_USE_RGB565 := false
USE_OVERLAY_COMPOSER_GPU := true

# Sensors
TARGET_USES_SENSORS_WRAPPER := true

# Shims
TARGET_LD_SHIM_LIBS += \
 	/system/vendor/lib/egl/libGLES_mali.so|libion_shim.so

# Low RAM (512 MB): Android Go build, small malloc footprint
MALLOC_SVELTE := true

# Init: model and SIM-count properties for the J100H and J100H/DS, plus a
# fallback Bluetooth address.
TARGET_INIT_VENDOR_LIB := //device/samsung/scx35-common:libinit_sec
TARGET_RECOVERY_DEVICE_MODULES := libinit_sec

# Android 12 build checks the legacy vendor tree still trips.
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
BUILD_BROKEN_VINTF_PRODUCT_COPY_FILES := true
BUILD_BROKEN_ENFORCE_SYSPROP_OWNER := true

# SELinux (j13g block devices and sysfs nodes)
BOARD_SEPOLICY_DIRS += device/samsung/j13g/sepolicy

# Recovery
TARGET_SPRD_CHARGER_BACKLIGHT_POWER := /sys/class/backlight/panel/bl_power
TARGET_RECOVERY_FSTAB := device/samsung/j13g/rootdir/recovery.fstab
# sprdfb scans 32bpp as ABGR + R/B switch = memory bytes R,G,B,A (verified
# on a J100H: BGRA_8888 turned the recovery accent olive).  Also used by the
# healthd charger UI via libminui.
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"
