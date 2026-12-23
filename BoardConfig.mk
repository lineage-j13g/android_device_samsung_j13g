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

# Inherit from scx30g common configs
include device/samsung/scx30g-common/BoardConfigCommon.mk

# Inherit from the proprietary version
include vendor/samsung/j13g/BoardConfigVendor.mk

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := SC7727S

# Partitions
# Conservative limits from the cm-14.1 SM-J100H tree. Verify before flashing.
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 1080033280
BOARD_USERDATAIMAGE_PARTITION_SIZE := 2428502016
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_FLASH_BLOCK_SIZE := 131072
TARGET_USERIMAGES_USE_EXT4 := true
BOARD_HAS_LARGE_FILESYSTEM := true

# Legacy camera HAL
LINKER_FORCED_SHIM_LIBS += /system/lib/hw/camera.sc8830.so|libmemoryheapion.so
TARGET_HAS_LEGACY_CAMERA_HAL1 := true

# WiFi
BOARD_WLAN_DEVICE := bcmdhd
BOARD_WLAN_DEVICE_REV := bcm4343
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
WIFI_DRIVER_FW_PATH_PARAM := "/sys/module/dhd/parameters/firmware_path"
WIFI_DRIVER_FW_PATH_STA := "/system/etc/wifi/bcmdhd_sta.bin"
WIFI_DRIVER_FW_PATH_AP := "/system/etc/wifi/bcmdhd_apsta.bin"
WIFI_DRIVER_NVRAM_PATH_PARAM := "/sys/module/dhd/parameters/nvram_path"
WIFI_DRIVER_NVRAM_PATH := "/system/etc/wifi/nvram_net.txt"
WIFI_BAND := 802_11_ABG
# The shared vendor tree installs its own macloader.
BOARD_HAVE_SAMSUNG_WIFI := false

# Kernel
TARGET_KERNEL_CONFIG := cyanogenmod_j13g_defconfig
TARGET_KERNEL_SOURCE := kernel/samsung/j13g
TARGET_KERNEL_CROSS_COMPILE_PREFIX := arm-eabi-
KERNEL_TOOLCHAIN := $(shell pwd)/prebuilts/gcc/linux-x86/arm/arm-eabi-4.7/bin

# Resolution
TARGET_SCREEN_HEIGHT := 800
TARGET_SCREEN_WIDTH := 480

# Assert
TARGET_OTA_ASSERT_DEVICE := SM-J100H,J100H,j13g,j13gxx,j13gdd

# Gralloc
TARGET_UPDATED_MALI := true
# The bundled dither path expects gpu_freq_cur, but this kernel exports gpu_cur_freq.
USE_SPRD_DITHER := false

# Override the shared quad-core device properties.
TARGET_SYSTEM_PROP := $(filter-out device/samsung/scx30g-common/system.prop,$(TARGET_SYSTEM_PROP))
TARGET_SYSTEM_PROP += device/samsung/j13g/system.prop
MALLOC_SVELTE := true

# Separate Spreadtrum DT image.
BOARD_CUSTOM_BOOTIMG_MK := device/samsung/j13g/mkbootimg.mk
BOARD_KERNEL_CMDLINE := console=ttyS1,115200n8 androidboot.hardware=sc8830
BOARD_KERNEL_TAGS_OFFSET := 0x00000100
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET) --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
TARGET_RECOVERY_FSTAB := device/samsung/j13g/rootdir/fstab.sc8830

# Match eMMC partitions by name across J1 revisions.
BOARD_SEPOLICY_M4DEFS += j13g_by_name=1
BOARD_SEPOLICY_DIRS += device/samsung/j13g/sepolicy
