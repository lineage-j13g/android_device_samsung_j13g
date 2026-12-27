#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

include hardware/sprd/sc7727s-common/BoardConfigCommon.mk
-include vendor/samsung/j13g/BoardConfigVendor.mk

TARGET_BOOTLOADER_BOARD_NAME := SC7727S
TARGET_OTA_ASSERT_DEVICE := SM-J100H,j13g

# Kernel, shared with this phone's TWRP
TARGET_KERNEL_SOURCE := kernel/samsung/j13g

# One device tree for each board id that S-Boot knows, in this order
BOARD_SPRD_DTBS := \
    sprd-sc7727s-samsung-wvga-r00.dtb \
    sprd-sc7727s-samsung-wvga-r00-4gb.dtb \
    sprd-sc7727s-samsung-wvga-r01.dtb \
    sprd-sc7727s-samsung-wvga-r02.dtb

# Partitions in bytes, from the phone's own table (PIT)
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 1090519040
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200

# The zip tool reads the partitions here.  The phone's recovery is TWRP and
# stays untouched, see the comment in that file.
TARGET_RECOVERY_FSTAB := device/samsung/j13g/rootdir/recovery.fstab
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
