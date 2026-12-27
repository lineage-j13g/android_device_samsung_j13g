#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

$(call inherit-product, hardware/sprd/sc7727s-common/common.mk)
$(call inherit-product-if-exists, vendor/samsung/j13g/j13g-vendor.mk)

DEVICE_PACKAGE_OVERLAYS += device/samsung/j13g/overlay

# 4.3 inch, 480x800
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := hdpi
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=240

# The keys below the screen do the job of the navigation bar
PRODUCT_PROPERTY_OVERRIDES += \
    qemu.hw.mainkeys=1

PRODUCT_COPY_FILES += \
    device/samsung/j13g/rootdir/fstab.sc8830:root/fstab.sc8830

# Keys and touch, named after the kernel's input devices
PRODUCT_COPY_FILES += \
    device/samsung/j13g/keylayout/sec_touchscreen.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/sec_touchscreen.kl \
    device/samsung/j13g/idc/sec_touchscreen.idc:$(TARGET_COPY_OUT_VENDOR)/usr/idc/sec_touchscreen.idc

# What this phone has.  The usual handheld_core_hardware.xml would promise a
# camera, a compass and location.
PRODUCT_COPY_FILES += \
    device/samsung/j13g/configs/permissions/j13g_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/j13g_core_hardware.xml
