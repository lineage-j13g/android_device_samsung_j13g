#
# Samsung Galaxy J1 3G (SM-J100H): size and smoothness tuning for
# LineageOS 19.1 on 512 MB of RAM and a 1,040 MiB system partition.
#
# Inherited by j13g.mk after go_defaults_512.mk, which already brings the Go
# memory policy (low_ram, profile-based boot image, speed-profile
# system_server, in-process network stack and tethering, jemalloc via
# MALLOC_SVELTE in the board config).
#

# /system filesystem (EROFS by default). BoardConfig.mk reads the same switch.
J13G_SYSTEM_EROFS ?= true

# ---- System image size -------------------------------------------------

# Leave out the command line extras of vendor/lineage/config/common.mk and
# the second (AOSP) launcher. See slim/Android.mk.
PRODUCT_PACKAGES += \
	j13g_slim

# No ART debug runtime and no Java local variable tables.
PRODUCT_ART_TARGET_INCLUDE_DEBUG_BUILD := false
PRODUCT_MINIMIZE_JAVA_DEBUG_INFO := true

# Shorter window and transition animations by default
# (overlay-perf/frameworks/base/packages/SettingsProvider).
DEVICE_PACKAGE_OVERLAYS += device/samsung/j13g/overlay-perf

# ---- Memory --------------------------------------------------------------

# lmkd: the kernel has PSI (backported) and no in-kernel lowmemorykiller,
# so lmkd runs in its default userspace PSI mode with the Android Go
# thresholds from go_defaults_*.prop (Android 12 rejects a second
# assignment of the same property in build.prop, so none are set here).

# A bounded JIT code cache (the kernel now has memfd_create()).
PRODUCT_PROPERTY_OVERRIDES += \
	dalvik.vm.jitinitialsize=64k \
	dalvik.vm.jitmaxsize=16m

# ---- Smoothness ----------------------------------------------------------

# dex2oat uses all four Cortex-A7 cores at boot, two for installs, and only
# one in the background so the UI keeps the others.
PRODUCT_PROPERTY_OVERRIDES += \
	dalvik.vm.boot-dex2oat-threads=4 \
	dalvik.vm.dex2oat-threads=2 \
	dalvik.vm.bg-dex2oat-threads=1

# No StrictMode red screen flashes on eng builds (on by default there; on this
# SoC nearly every app trips it and the extra drawing costs frames).
PRODUCT_PROPERTY_OVERRIDES += \
	persist.sys.strictmode.visual=false
