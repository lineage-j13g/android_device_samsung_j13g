# Kernel work

All of it in drivers of our own, in device trees and in option files. No changes to regular kernel files.

| # | Task | Needed for | Size | Blocks the release |
|---|---|---|---|---|
| K1 | KMS screen driver | any picture | large | yes |
| K2 | `sprd_android.config` | network, storage, USB | small | yes |
| K3 | `state` for the vibrator | vibration | tiny | no |
| K4 | Headphone detection and headset buttons | sound | medium | yes |
| K5 | Contiguous memory: size and use | picture, video | small, needs measuring | yes |
| K6 | Hardware video with gralloc buffers | video | small to medium | yes |
| K7 | Hotspot with `brcmfmac` | hotspot | unknown | yes |
| K8 | Sensors in a kernel buffer | saves power | medium | no |
| K9 | Remove `panel_off=0` for the ROM | screen really off | tiny | yes |

## K1: KMS driver for the SCX30G display controller

**Now.** `drivers/video/fbdev/sprd-scx30g-fb.c` (425 lines) and `sprd-scx30g-dsi.c` (440 lines) take over what the boot loader started: DISPC at `0x20800000`, DSI at `0x21800000`, interrupt SPI 46, panel S6D77A1, 480x800, video mode. Turning the panel off and on works on the phone.

**Target.** `drivers/gpu/drm/sprd/`, an atomic DRM driver:

| KMS object | What it is here |
|---|---|
| CRTC | DISPC, with vblank interrupt |
| Primary plane | layer OSD: RGB, 32 and 16 bit, block alpha, pitch |
| Overlay plane | layer IMG: YUV 4:2:0 and 4:2:2 in up to three planes, also RGB, with the colour matrix registers `Y2R_*` |
| Encoder, connector | DSI, always connected |
| Panel | S6D77A1 as `drm_panel`, picked by the boot loader's `lcd_id=` as today |

Helpers of 4.19: `drm_atomic_helper`, `drm_gem_cma_helper` (the controller has no address translation in use, so buffers must be contiguous), `drm_fb_cma_helper`, framebuffer emulation for `/dev/graphics/fb0`.

**Requirements**

1. Takes over the running picture without a black gap; nothing touches the panel's reset pin before the first real switch-off.
2. Atomic commits, non-blocking, with an event at vblank and an input fence per plane.
3. Buffers from other drivers (PRIME import) are accepted if contiguous, otherwise refused cleanly.
4. `DISPC_BUF_THRES` 0x09600960, as today, or the picture shakes when memory is slow to wake up.
5. Off and on in the order that works today, with a reset of the controller on the way back.
6. TWRP and Alpine keep working on the emulated framebuffer, in the right colours.
7. The driver name is `sprd-drm`; Mesa needs exactly this name (06).
8. It must be the first DRM device (`card0`). Lima also makes a `card` node; it stays a module and loads later.
9. An unknown panel stays on and usable, as today.

**Steps**

| Step | Result | Test |
|---|---|---|
| a | Emulator: DISPC model with vblank interrupt, second layer, YUV, buffer addresses | a register test program |
| b | CRTC, primary plane, connector, fb emulation | TWRP looks as before, `modetest` lists everything |
| c | Page flips with events and fences | 10,000 flips, none lost, no tearing in the emulator's screenshots |
| d | Overlay plane, RGB and YUV | colour bars compared pixel by pixel |
| e | Off, on, sleep | 200 rounds in the emulator, 20 on the phone |
| f | Lima draws, KMS shows, without copying | `kmscube`-like test on the phone |
| g | The old fbdev driver goes away | TWRP and Alpine tests again |

Until step g, both drivers exist and a kernel option picks one, so TWRP is never without a picture.

**Open.** Whether the layers can be stacked in both orders; whether IMG can scale (the vendor scales with a separate unit, GSP; that unit is not part of this plan).

## K2: options for Android

`arch/arm/configs/sprd_android.config`, on top of the normal configuration. Content: the list in 02, plus the command line `androidboot.hardware=sc7727s androidboot.selinux=permissive mem_sleep_default=s2idle`. It has to be built in, because S-Boot ignores the one in the boot image.

## K3: vibrator

`leds-sc2723-vibrator.c` gets a `state` attribute. The stock Android module then works as it is.

## K4: headphones

The kernel has no plug detection. The vendor's device tree names GPIO 237 for the plug and GPIO 239 for the button, and tells three-pole from four-pole plugs and the buttons apart by a voltage on the PMIC's ADC. Plan: a small driver on top of ALSA's jack functions that reports `SW_HEADPHONE_INSERT`, `SW_MICROPHONE_INSERT` and the media keys. The thresholds go into the device tree.

Android picks this up through input events (`config_useDevInputEventForAudioJack`).

## K5: contiguous memory

Today 32 MiB are set aside for video and shared with ordinary memory. A screen buffer takes 1.5 MiB. Rough need: up to 15 MiB for windows, 15 to 30 MiB for a 720p video. The size is found by measuring in P4 and P8. Start value for Android: 48 MiB. Every MiB more makes life harder for apps, so it stays as small as possible.

## K6: video

`VSP_MAP_BUFFER` already turns a dma-buf into an address for the codec. To check: contiguous buffers from the KMS driver are accepted, a reference is held as long as the codec uses one, and caches are written back at the right moments. The device node may read and write all memory, so only the media service gets access.

## K7: hotspot

See 09. If the stock hotspot firmware is needed, the driver has to be reloaded with another file. That is possible without a kernel change if both are separate module loads.

## K8 and K9

K8: today each sensor value is a separate read over I2C. Good enough for turning the screen. K9: the TWRP image passes `sprd_scx30g_fb.panel_off=0`; the Android option file simply does not.
