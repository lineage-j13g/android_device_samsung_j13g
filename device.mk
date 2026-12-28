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
    device/samsung/j13g/keylayout/sci-keypad.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/sci-keypad.kl \
    device/samsung/j13g/keylayout/sec_touchscreen.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/sec_touchscreen.kl \
    device/samsung/j13g/idc/sec_touchscreen.idc:$(TARGET_COPY_OUT_VENDOR)/usr/idc/sec_touchscreen.idc

# What this phone has.  The usual handheld_core_hardware.xml would promise a
# compass.
PRODUCT_COPY_FILES += \
    device/samsung/j13g/configs/permissions/j13g_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/j13g_core_hardware.xml

# How the sound chip is wired
PRODUCT_COPY_FILES += \
    device/samsung/j13g/configs/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml

# Accelerometer (K2HH) and proximity (CM36672P)
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.proximity.xml

# GPS
PRODUCT_COPY_FILES += \
    device/samsung/j13g/configs/gps/gps.xml:$(TARGET_COPY_OUT_VENDOR)/etc/gps.xml \
    frameworks/native/data/etc/android.hardware.location.gps.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.location.gps.xml

# Cameras: side, orientation, focal length and size of the sensor in mm, then
# the sensor's modes for preview and photo.  Sensor sizes and the front camera's
# focal length are estimates.  The back camera's 1280x720 gives no picture.
PRODUCT_PROPERTY_OVERRIDES += \
    ro.vendor.camera.0=back,90,3.31,3.63x2.72,640x480,2592x1944,focus,light \
    ro.vendor.camera.1=front,270,2.42,2.80x2.10,640x480,1600x1200

PRODUCT_COPY_FILES += \
    device/samsung/j13g/configs/media_profiles_V1_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_V1_0.xml \
    frameworks/native/data/etc/android.hardware.camera.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.xml \
    frameworks/native/data/etc/android.hardware.camera.autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.autofocus.xml \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.flash-autofocus.xml \
    frameworks/native/data/etc/android.hardware.camera.front.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.front.xml
