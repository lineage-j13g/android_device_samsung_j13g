# Copyright (C) 2017 The Lineage Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

LOCAL_PATH := device/samsung/j13g

# Telephony base
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Android Go: 512 MB of RAM.  go_defaults_512 sets ro.config.low_ram=true,
# the 512 MB Dalvik heap. Tell the common tree to keep the Go heap and
# compiler defaults.
SCX35_LOW_RAM := true
# The J1 ships its own audio calibration (audio_hw.xml, audio_para,
# codec_pga.xml, tiny_hw.xml from proprietary-files-j13g.txt): its routes use
# the j13g codec's controls.  Read by scx35-common/common.mk, so set first.
SCX35_DEVICE_AUDIO_CONFIGS := true
$(call inherit-product, $(SRC_TARGET_DIR)/product/go_defaults_512.mk)

# Size, RAM and smoothness tuning for 512 MB RAM and a 1,040 MiB /system.
$(call inherit-product, $(LOCAL_PATH)/j13g-perf.mk)

# AAPT: WVGA 240 dpi
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := hdpi

# Overlays
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# Inherit from vendor tree
$(call inherit-product-if-exists, vendor/samsung/j13g/j13g-vendor.mk)

# The legacy graphics, VSP and camera nodes need their owners in the vendor
# ueventd file as well (as on the SM-T560 Preview 2).
PRODUCT_COPY_FILES += \
	device/samsung/scx35-common/rootdir/ueventd.sc8830.rc:$(TARGET_COPY_OUT_VENDOR)/etc/ueventd.rc

# Inherit from SC8830 platform configuration
$(call inherit-product, device/samsung/scx35-common/common.mk)

# Telephony / RIL
PRODUCT_PACKAGES += \
	librilutils \
	libril_shim \
	libphoneserver_shim \
	libatchannel \
	libsecril-client \
	libsecril-shim \
	modemd \
	modem_control

PRODUCT_PROPERTY_OVERRIDES += \
	ro.radio.modemtype=w \
	rild.libpath=/system/vendor/lib/libsecril-shim.so \
	vendor.rild.libpath=/system/vendor/lib/libsecril-shim.so \
	ro.com.android.mobiledata=false

PRODUCT_COPY_FILES += \
	frameworks/native/data/etc/android.hardware.telephony.gsm.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/android.hardware.telephony.gsm.xml \
	$(LOCAL_PATH)/ril/init/at_distributor.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/at_distributor.rc \
	$(LOCAL_PATH)/ril/init/data.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/data.rc \
	$(LOCAL_PATH)/ril/init/dns.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/dns.rc \
	$(LOCAL_PATH)/ril/init/engpc.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/engpc.rc \
	$(LOCAL_PATH)/ril/init/j13g-ril.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/j13g-ril.rc \
	$(LOCAL_PATH)/ril/init/kill_phone.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/kill_phone.rc \
	$(LOCAL_PATH)/ril/init/modem_control.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/modem_control.rc \
	$(LOCAL_PATH)/ril/init/modemd.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/modemd.rc \
	$(LOCAL_PATH)/ril/init/nvitemd.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/nvitemd.rc \
	$(LOCAL_PATH)/ril/init/phoneserver.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/phoneserver.rc \
	$(LOCAL_PATH)/ril/init/refnotify.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/refnotify.rc \
	$(LOCAL_PATH)/ril/init/rild.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/rild.legacy.rc \
	$(LOCAL_PATH)/ril/init/smd_symlink.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/smd_symlink.rc \
	$(LOCAL_PATH)/ril/init/zz-j13g-rild-override.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/zz-j13g-rild-override.rc

# Boot animation
TARGET_SCREEN_HEIGHT := 800
TARGET_SCREEN_WIDTH := 480
# Boot animation frames at 240x400 (upscaled): far less RAM during boot.
TARGET_BOOTANIMATION_HALF_RES := true

# Keylayouts and input device configuration.  Input names on the 3.10
# kernel: sci-keypad (Volume, Home, Power), sec_touchscreen (Zinitix BT432
# panel + capacitive Recents/Back keys), headset-keyboard.
PRODUCT_COPY_FILES += \
	$(LOCAL_PATH)/keylayout/sec_touchscreen.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/sec_touchscreen.kl \
	$(LOCAL_PATH)/keylayout/sci-keypad.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/sci-keypad.kl \
	$(LOCAL_PATH)/keylayout/headset-keyboard.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/headset-keyboard.kl \
	$(LOCAL_PATH)/idc/sec_touchscreen.idc:$(TARGET_COPY_OUT_VENDOR)/usr/idc/sec_touchscreen.idc

# j13g hardware: sysfs permissions and zram swap
PRODUCT_COPY_FILES += \
	$(LOCAL_PATH)/rootdir/init.j13g.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.j13g.rc


# Media
PRODUCT_PACKAGES += \
	media_profiles_V1_0.xml

PRODUCT_PROPERTY_OVERRIDES += \
	media.stagefright.legacyencoder=true \
	media.stagefright.less-secure=true

# Camera: HAL1 through the camera2 legacy shim restored by the Preview 2
# frameworks patches; the AOSP Camera2 app comes with the handheld product.
# (Snap is no longer part of LineageOS 19.1.)
PRODUCT_PACKAGES += \
	camera.sc8830 \
	libmemoryheapion_sprd_legacy

# Sensors
PRODUCT_PACKAGES += \
	sensors.sc8830

# Set those variables here to overwrite the inherited values.
PRODUCT_NAME := full_j13g
PRODUCT_DEVICE := j13g
PRODUCT_BRAND := samsung
PRODUCT_MANUFACTURER := samsung
PRODUCT_MODEL := SM-J100H

# Excluded hardware features
PRODUCT_COPY_FILES += device/samsung/j13g/configs/permissions/j13g_excluded_hardware.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/j13g_excluded_hardware.xml

# Root filesystem
PRODUCT_PACKAGES += \
    fstab.sc8830

# First-stage init mounts /system from the hardware fstab in the ramdisk.
PRODUCT_COPY_FILES += \
    device/samsung/j13g/rootdir/fstab.sc8830:$(TARGET_COPY_OUT_RAMDISK)/fstab.sc8830

PRODUCT_PACKAGES += \
	vendor.lineage.touch@1.0-service.scx35 \
	android.hardware.light@2.0-service

# Advertise the rear camera flash used by the HAL1 torch wrapper.
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.flash-autofocus.xml

# Offline charging: the standalone sprd_charger is Android 9 only; Android 12
# uses the health 2.1 HAL and the AOSP charger (as on the SM-T560).
PRODUCT_PACKAGES += \
	android.hardware.health@2.1-impl \
	android.hardware.health@2.1-service

# Reboot to recovery: the J1 has no /misc partition, the kernel reboot
# notifier selects recovery (patches/system_core).
PRODUCT_VENDOR_PROPERTIES += \
	ro.vendor.recovery_reboot_via_kernel=true

# This kernel uses xt_qtaguid, not eBPF, for traffic accounting.
PRODUCT_SYSTEM_PROPERTIES += \
	ro.kernel.ebpf.supported=false

# Skip the FP16 RenderEngine shader warm-up on the legacy Mali driver.
PRODUCT_SYSTEM_PROPERTIES += \
	service.sf.prime_shader_cache=0
