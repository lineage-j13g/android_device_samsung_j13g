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

# lmkd: Linux 3.10 has no PSI. lmkd programs the in-kernel lowmemorykiller
# minfree tables, and kills the heaviest task within a level first.
PRODUCT_PROPERTY_OVERRIDES += \
	ro.lmk.use_psi=false \
	ro.lmk.use_minfree_levels=true \
	ro.lmk.kill_heaviest_task=true

# ART: random readahead for dex/oat page faults (less page cache churn), and
# drop compiled code of apps not used for 10 days back to verify.
PRODUCT_PROPERTY_OVERRIDES += \
	dalvik.vm.madvise-random=true \
	pm.dexopt.downgrade_after_inactive_days=10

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
