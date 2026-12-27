#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

ifeq ($(TARGET_DEVICE),j13g)
LOCAL_PATH := $(call my-dir)

# An empty package that takes the place of the camera app
include $(CLEAR_VARS)
LOCAL_MODULE := j13g_without_camera
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_OVERRIDES_PACKAGES := Camera2
LOCAL_UNINSTALLABLE_MODULE := true
LOCAL_SRC_FILES := AndroidProducts.mk
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_MODULE_SUFFIX := .txt
include $(BUILD_PREBUILT)
endif
