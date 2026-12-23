# Derived from remilia15/scx35-common. The cm-14.1 core Makefile already
# supplies --dt in both sets of INTERNAL_*IMAGE_ARGS.
J13G_DTBTOOL := $(HOST_OUT_EXECUTABLES)/dtbToolCM$(HOST_EXECUTABLE_SUFFIX)
J13G_KERNEL_OUT := $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ

$(INSTALLED_DTIMAGE_TARGET): $(J13G_DTBTOOL) $(INSTALLED_KERNEL_TARGET)
	$(hide) $(J13G_DTBTOOL) -o $@ -s $(BOARD_KERNEL_PAGESIZE) \
	    -p $(J13G_KERNEL_OUT)/scripts/dtc/ $(J13G_KERNEL_OUT)/arch/arm/boot/dts/
	$(hide) test -s $@

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_FILES) $(INSTALLED_DTIMAGE_TARGET)
	$(hide) $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) \
	    $(BOARD_MKBOOTIMG_ARGS) --output $@
	$(hide) printf 'SEANDROIDENFORCE\n' >> $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)

$(INSTALLED_RECOVERYIMAGE_TARGET): $(MKBOOTIMG) $(recovery_ramdisk) $(recovery_kernel) $(INSTALLED_DTIMAGE_TARGET)
	$(call build-recoveryimage-target,$@)
