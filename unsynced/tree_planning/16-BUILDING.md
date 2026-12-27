# Building on the NAS

## Needs

| | |
|---|---|
| Disk | about 100 GB for the sources (less with `--depth=1`), about 60 to 100 GB for the build, 20 to 50 GB for ccache. Your 225 GB are enough, but tight next to another Android tree |
| Memory | 16 GB comfortable; with 8 GB add swap and build with fewer jobs |
| System | distrobox with Ubuntu 18.04 or 20.04. Android 9 needs Python 2 and `libncurses5` |
| Java | comes with the source |

The figures for disk and memory are experience values for Android 9, not measured on your NAS.

## Kernel compiler

Checked on 2026-12-27: the kernel builds with Android's GCC 4.9, all modules included, and starts TWRP in the emulator without a warning. I used the copy from LineageOS 17.1, because the one for 16.0 was not reachable; it should be the same compiler, which P0 confirms. Two things matter:

* Prefix `arm-linux-androidkernel-` (LineageOS's default). It uses the linker `ld.bfd`, with which the test was made. With `arm-linux-androideabi-`, the linker is `gold`, and the kernel does not link.
* Therefore no compiler from the NAS's system is needed, unlike for the TWRP build.

```make
TARGET_KERNEL_SOURCE := kernel/samsung/j13g
TARGET_KERNEL_CONFIG := sprd_sc7727s_defconfig
TARGET_KERNEL_ADDITIONAL_CONFIG := sprd_android.config
TARGET_KERNEL_CROSS_COMPILE_PREFIX := arm-linux-androidkernel-
BOARD_KERNEL_IMAGE_NAME := zImage
```

## Steps (once the trees exist)

```bash
mkdir -p ~/lineage16 && cd ~/lineage16
repo init -u https://github.com/LineageOS/android.git -b lineage-16.0 --depth=1 --no-clone-bundle
mkdir -p .repo/local_manifests
cp /path/to/j13g.xml .repo/local_manifests/
repo sync -c -j4 --no-tags

source build/envsetup.sh
lunch lineage_j13g-userdebug
mka bacon
```

`unsynced/` lies next to the source folders. `repo` does not know it and leaves it alone, as long as you do not run `git clean` in the top folder.

## If a build fails

Send me the last 100 lines and `out/error.log`. To save time, the parts can be built one by one: `mka bootimage`, `mka libGLES_mesa`, `mka audio.primary.sc7727s`.
