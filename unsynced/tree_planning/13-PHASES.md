# Phases

Each phase ends with its tests. "Done" needs the emulator **and**, where marked, phone B. A phase that fails does not get passed over silently: it goes into 15-RISKS.md.

```
P0 prepare -> P1 kernel options -> P3 first boot -> P4 picture -> P5 basics -+-> P6 network, USB --+
        \-> P2 KMS driver -----------------------/                            +-> P7 sound ---------+-> P10 tuning -> P11 release
         \-> H hotspot trial (Alpine)                                         +-> P8 video ---------+
                                                                              +-> P9 Bluetooth, sensors (not blocking)
```

## P0: Preparation

* Phone B: read the partition sizes; back up `efs` and `prodnv` again (they stay with you).
* NAS: space, distrobox, `repo sync` with our manifest (16).
* Access for me: `android.googlesource.com` and `gitlab.freedesktop.org`. Then the open points about AOSP's `libdrm`, `drm_hwcomposer` and Mesa can be settled.
* Skeleton of the four trees.

**Done when:** `lunch lineage_j13g-userdebug` runs without an error and `mka nothing` ends well.

## H: Hotspot trial (any time from now)

`iw list` and `hostapd` in Alpine, trials 1 to 3 from 09. **Done when:** we know which firmware the ROM ships. *Phone.*

## P1: Kernel options and build

* `sprd_android.config` (K2), `state` for the vibrator (K3).
* Kernel built by the ROM build with GCC 4.9, modules, `dt.img`, boot image with a filled-up ramdisk.

**Tests:** option list against 02; image opened and checked by script; the same kernel starts TWRP in the emulator and passes the old check scripts.
**Done when:** `mka bootimage` gives an image that reaches init. *Phone: started from RECOVERY first, never from KERNEL.*

## P2: KMS driver (K1)

Steps a to g from 05. Runs alongside P1 and P3.

**Tests:** `modetest`, 10,000 page flips, colour bars, off and on, sleep; TWRP and Alpine on the emulated framebuffer.
**Done when:** Lima draws and KMS shows on the phone, and TWRP looks as before. *Phone.*

## P3: First boot without graphics

* Smallest set: init, SELinux files, HAL manifest, health, Keymaster, memory settings, ADB.
* In the emulator with SwiftShader on the KMS model.

**Tests:** all services up, no service restarting in a loop; list of missing files and refused accesses; time to `sys.boot_completed`.
**Done when:** the emulator reaches the home screen (slowly), and the phone gives an ADB shell with a complete `logcat`. *Phone.*

## P4: Picture

Mesa, `gbm_gralloc`, composer (06).

**Tests:** EGL and GLES pictures, layers, 30 minutes of random touches, memory of buffers.
**Done when:** boot animation, setup and home screen on the phone, drawn by the GPU. *Phone.*

## P5: Basics

Touch, keys, backlight, vibrator, battery, charging screen, SD card, power menu, clock.

**Tests:** list per part, 20 restarts, charging while switched off, SD card in vfat and exFAT.
**Done when:** the phone can be used offline for a day without a fault. *Phone.*

## P6: Network and USB (release condition)

Wi-Fi, addresses, hotspot, MTP, tethering (09). **Done when:** the table of tests in 09 is passed except for Bluetooth. *Phone.*

## P7: Sound (release condition)

Headphone detection (K4), audio HAL (08). **Done when:** tests in 08 passed and you have listened. *Phone.*

## P8: Hardware video (release condition)

K6, H.264 decoding first, then the other formats (07). **Done when:** H.264 up to 720p plays smoothly and with the right colours in Android's own player, for 1 hour. *Phone.*

## P9: Bluetooth and sensors (does not block)

`btlinux`, music, IIO sensors. **Done when:** a headset plays music and the screen turns. *Phone.*

## P10: Tuning

Measure first, then change: free memory after start, how many apps stay open, start times, size of `system`, contiguous memory, shader cache, ext4 against f2fs, light sleep.

**Done when:** before-and-after values are in the log and the limits of 11 are kept. *Phone.*

## P11: Release

* Installable zip for TWRP; installing over the old ROM with a wipe; way back to the old ROM.
* All tests from the start, on phone B; then phone A, locked TWRP first.
* README in every tree, list of closed files, **known limits: no calls, no emergency calls, no camera, no GPS**.
* Push to GitHub when you say so.

**Done when:** a stranger with the README could build and install it.

## After that

Modem, deep sleep, camera, GPS, FM radio, a newer Android. Each gets its own plan.

## Who does what

| | |
|---|---|
| Me | trees, kernel, emulator tests, scripts, reading logs |
| You | builds on the NAS, flashing, tests with eyes and ears, decisions |

What I can build here myself: kernel, Mesa (against Android 9's headers), HALs as far as they compile without the full source, boot images. What only the NAS can: the ROM.
