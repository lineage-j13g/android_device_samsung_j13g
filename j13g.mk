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
# the 512 MB dalvik heap and lmkd tuning.  SCX35_LOW_RAM makes
# scx35-common skip its tablet heap, low_ram=false and "speed" dexopt
# defaults; it must be set before scx35-common/common.mk is inherited.
SCX35_LOW_RAM := true
# The J1 ships its own audio calibration (audio_hw.xml, audio_para,
# codec_pga.xml, tiny_hw.xml from proprietary-files-j13g.txt): its routes use
# the j13g codec's controls.  Read by scx35-common/common.mk, so set first.
SCX35_DEVICE_AUDIO_CONFIGS := true
# ...except audio_hw.xml (modem pipes / I2S switches, same values as the J1's
# stock file, but in the schema the HAL expects - see proprietary-files-j13g.txt).
PRODUCT_PACKAGES += \
	audio_hw.xml
$(call inherit-product, $(SRC_TARGET_DIR)/product/go_defaults_512.mk)

PRODUCT_PROPERTY_OVERRIDES += \
	ro.config.low_ram=true \
	ro.lmk.use_psi=false

# Smaller system image / less RAM:
# - no debug ART runtime (libartd & co.) even on eng/userdebug builds,
# - Java debug info stripped from framework and apps.
PRODUCT_ART_TARGET_INCLUDE_DEBUG_BUILD := false
PRODUCT_MINIMIZE_JAVA_DEBUG_INFO := true

# Slim app set (slim/Android.mk): TrebuchetGo (Launcher3 Go flavour, no
# QuickStep) instead of TrebuchetQuickStep; no AudioFX DSP, live wallpaper
# picker or LockClock widget.  Set J13G_SLIM := false to keep Lineage's set.
J13G_SLIM ?= false
ifeq ($(J13G_SLIM),true)
PRODUCT_PACKAGES += \
	J13GRemovePackages \
	TrebuchetGo
endif

# AAPT: WVGA 240 dpi
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := hdpi

# Overlays
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# Inherit from vendor tree
$(call inherit-product-if-exists, vendor/samsung/j13g/j13g-vendor.mk)

# Inherit from SC8830 platform configuration
$(call inherit-product, device/samsung/scx35-common/common.mk)

# Telephony / RIL
PRODUCT_PACKAGES += \
	SamsungServiceMode \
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
	$(LOCAL_PATH)/ril/init/smd_symlink.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/smd_symlink.rc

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

# j13g hardware: sysfs permissions, zram LZ4
PRODUCT_COPY_FILES += \
	$(LOCAL_PATH)/rootdir/init.j13g.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.j13g.rc


# Media
PRODUCT_PACKAGES += \
	media_profiles_V1_0.xml

PRODUCT_PROPERTY_OVERRIDES += \
	media.stagefright.legacyencoder=true \
	media.stagefright.less-secure=true

# Camera
PRODUCT_PACKAGES += \
	Snap \
	camera.sc8830 \
	libmemoryheapion_sprd_legacy

# Sensors
PRODUCT_PACKAGES += \
	sensors.sc8830

# WiFi
$(call inherit-product, hardware/broadcom/wlan/bcmdhd/config/config-bcm.mk)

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

# The rear camera has a separate SM5701 torch.
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.flash-autofocus.xml

# SPRD offline charger
PRODUCT_PACKAGES += \
    sprd_charger
