#
# j13g: keep heavy optional apps out of the 1 GB system image and 512 MB RAM.
# LOCAL_OVERRIDES_PACKAGES drops the listed modules from the build when this
# module is installed (j13g.mk adds it unless J13G_SLIM := false).
#
LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)
LOCAL_MODULE := J13GRemovePackages
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_OVERRIDES_PACKAGES := \
	AudioFX \
	LiveWallpapersPicker \
	LockClock \
	TrebuchetQuickStep
LOCAL_UNINSTALLABLE_MODULE := true
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_SRC_FILES := /dev/null
include $(BUILD_PREBUILT)
