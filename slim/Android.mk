#
# j13g_slim: keep modules that vendor/lineage/config/common.mk and the AOSP
# handheld product add out of the 1,040 MiB system image.
#
# LOCAL_OVERRIDES_MODULES on an EXECUTABLES module makes the build filter
# the listed names out of PRODUCT_PACKAGES (build/make/core/main.mk). The
# module itself installs a one-line marker script.
#
# Set J13G_SLIM := false to build the full LineageOS package set.
#

LOCAL_PATH := $(call my-dir)

J13G_SLIM ?= true

include $(CLEAR_VARS)
LOCAL_MODULE := j13g_slim
LOCAL_MODULE_CLASS := EXECUTABLES
LOCAL_MODULE_STEM := j13g-slim
LOCAL_SRC_FILES := j13g-slim.sh
LOCAL_MODULE_TAGS := optional
ifeq ($(J13G_SLIM),true)
LOCAL_OVERRIDES_MODULES := \
	7z \
	bash \
	curl \
	fsck.ntfs \
	htop \
	lib7z \
	mkfs.ntfs \
	mount.ntfs \
	nano \
	pigz \
	rsync \
	scp \
	sftp \
	ssh \
	ssh-keygen \
	sshd \
	sshd_config \
	start-ssh \
	unrar \
	vim \
	zip \
	Launcher3QuickStep \
	QuickSearchBox
endif
# build-manifest runs `repo manifest` (vendor/lineage/config/common.mk). It
# only records the source revisions in /system/etc/build-manifest.xml, so
# skip it in checkouts without the repo metadata.
ifeq ($(wildcard .repo/repo/repo),)
LOCAL_OVERRIDES_MODULES += build-manifest
endif
include $(BUILD_PREBUILT)
