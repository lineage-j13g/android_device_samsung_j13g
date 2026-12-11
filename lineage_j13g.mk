# Include Lineage telephony packages and APN configuration.
$(call inherit-product, vendor/lineage/config/telephony.mk)

# Release name
PRODUCT_RELEASE_NAME := j13g

# Keep the base Lineage configuration to omit AudioFX and LockClock from common_mobile.mk.
$(call inherit-product, vendor/lineage/config/common.mk)

PRODUCT_PACKAGES += \
    ExactCalculator \
    Jelly \
    LatinIME \
    TrebuchetQuickStep

PRODUCT_PACKAGE_OVERLAYS += vendor/lineage/overlay/dictionaries
PRODUCT_PRODUCT_PROPERTIES += \
    ro.config.notification_sound=Argon.ogg \
    ro.config.alarm_alert=Hassium.ogg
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
