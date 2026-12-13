# Include Lineage telephony packages and APN configuration.
$(call inherit-product, vendor/lineage/config/telephony.mk)

# Release name
PRODUCT_RELEASE_NAME := j13g

# Base Lineage configuration only: common_mobile.mk would add AudioFX,
# Eleven, Etar, Seedvault, the wallet and the full Trebuchet, which neither
# the 1,040 MiB system partition nor 512 MB of RAM can afford.
$(call inherit-product, vendor/lineage/config/common.mk)
include vendor/lineage/config/aosp_audio.mk

PRODUCT_PACKAGES += \
    ExactCalculator \
    Jelly \
    LatinIME \
    TrebuchetQuickStepGo \
    charger_res_images \
    lineage_charger_animation

PRODUCT_DEXPREOPT_SPEED_APPS += \
    TrebuchetQuickStepGo

PRODUCT_PACKAGE_OVERLAYS += vendor/lineage/overlay/dictionaries
PRODUCT_PRODUCT_PROPERTIES += \
    ro.config.notification_sound=Argon.ogg \
    ro.config.alarm_alert=Hassium.ogg

# The J100H shipped with Android 4.4.
PRODUCT_SHIPPING_API_LEVEL := 19

# Inherit device configuration
$(call inherit-product, device/samsung/j13g/j13g.mk)

## Device identifier. This must come after all inclusions
PRODUCT_DEVICE := j13g
PRODUCT_NAME := lineage_j13g
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-J100H
PRODUCT_MANUFACTURER := samsung
PRODUCT_CHARACTERISTICS := phone

# Stock build fingerprint: last SM-J100H firmware, J100HXXU0AQA2 (4.4.4,
# 2017-01-13).  Product name and build ID follow Samsung's 4.4.4 scheme;
# check them against a stock /system/build.prop before release.
BUILD_FINGERPRINT := "samsung/j13gxx/j13g:4.4.4/KTU84P/J100HXXU0AQA2:user/release-keys"
PRIVATE_BUILD_DESC := "j13gxx-user 4.4.4 KTU84P J100HXXU0AQA2 release-keys"

PRODUCT_PROPERTY_OVERRIDES += \
	ro.build.fingerprint=$(BUILD_FINGERPRINT)
