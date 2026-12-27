# Graphics

```
apps, SystemUI -- OpenGL ES 2.0 --> Mesa (libGLES_mesa, Lima) --> /dev/dri/renderD128
      |                                                             (Mali-400)
      |  buffers (dma-buf) from gralloc.gbm
      v
SurfaceFlinger -- HWC2 --> hwcomposer.drm --> /dev/dri/card0 (sprd-drm, K1) --> panel
```

## Parts

| Part | Choice | Second choice |
|---|---|---|
| OpenGL | Mesa 21.1.8, driver `lima` with `kmsro` | Mesa 20.1 from android-x86's Pie branch |
| Buffers | `gbm_gralloc` (gralloc 0) | `minigbm` with a small backend for our driver |
| Composer | `drm_hwcomposer` from android-x86's Pie branch, as a folder in `sc7727s-common` | a small composer of our own for two layers |
| `libdrm` | our own copy, 2.4.97 or newer | - |
| HIDL | stock `allocator@2.0`, `mapper@2.0`, `composer@2.1` services | - |
| Vulkan | none; the GPU cannot do it | - |

## Why Mesa 21.1.8

* Android 9 comes with Mesa 17.0.4, which has no Lima (checked).
* Android 9 builds with `Android.mk` files. Mesa has them up to 21.1.8, also for `lima` and `kmsro` (checked); in 21.2.6 they are gone. Later versions need Meson, which would mean a second build system on the NAS.
* android-x86's Pie branch is a development state from October 2019, when Lima was young. The phone's correct pictures were made with Mesa 22.3.
* To be tried first in P4: does 21.1.8 compile with Android 9's compiler and headers? If not: 20.1 with Lima's later fixes carried over.

## Our change to Mesa

One entry: the display driver name `sprd-drm` in `kmsro`, so that buffers for the screen come from the display driver and are drawn by Lima. Mesa does the same for a dozen other chips. It is our own fork, so AOSP stays untouched.

## How a buffer travels

1. An app asks for a buffer. `gbm_gralloc` opens `/dev/dri/card0` (property `gralloc.gbm.device`).
2. Buffers that the composer may show are contiguous and come from `sprd-drm`. All others come from Lima in ordinary memory.
3. Mesa draws. The end of drawing is a fence in the dma-buf.
4. The composer puts at most **two** layers on the hardware: OSD, and IMG for video. Everything else is drawn together by the GPU first.

## Known weak points

| Point | Plan |
|---|---|
| `gbm_gralloc` marks almost every window as "may be shown", so almost everything becomes contiguous | Measure in P4. If memory runs short, only full-screen windows and video get it |
| `gbm_gralloc` has only a makeshift for YV12 and no NV12, which the video codec writes | We add proper two-plane formats |
| Can Lima use NV12 as a texture? | Expected (Mesa converts it in the shader), tested in P4. Otherwise video always goes through the IMG layer |
| Two card nodes, `card0` and Lima's own | Paths set explicitly, never guessed |
| Mesa's shader compiler is slow on this CPU | Shader cache on `/data`, checked in P10 |
| One pixel core | Animations at half length as a default overlay, if measurements call for it |

## Settings

`BOARD_GPU_DRIVERS := kmsro lima`, `USE_OPENGL_RENDERER := true`, `TARGET_USES_HWC2 := true`, `ro.opengles.version=131072`, `ro.hardware.egl=mesa`, `ro.hardware.gralloc=gbm`, `ro.hardware.hwcomposer=drm`, `ro.sf.lcd_density=240`. These go into `sc7727s-common`, except for the density.

## Tests

* EGL and GLES test programs with known pictures, compared by checksum.
* `dumpsys SurfaceFlinger`: which layers are on the hardware.
* 30 minutes of random touches without a lost buffer (`/sys/kernel/debug/dma_buf/bufinfo`).
* In the emulator the GPU model cannot run shaders. There, Android runs with the software renderer SwiftShader and tests everything except the GPU.
