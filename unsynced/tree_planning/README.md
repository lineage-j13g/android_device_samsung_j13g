# LineageOS 16.0 on Linux 4.19 for the Samsung Galaxy J1 3G (SM-J100H)

Plan for new device trees, written from scratch. Status: **planning, nothing is built yet**. Date: 2026-12-27.

## The idea in five lines

1. The kernel is Linux 4.19.325 with standard interfaces (DRM, ALSA, IIO, input, V4L2, nl80211).
2. Android talks to those interfaces with stock AOSP HALs, or with small open ones of our own.
3. AOSP and LineageOS sources stay unpatched. What we need differently goes into our own repositories.
4. Closed files: firmware for Wi-Fi and Bluetooth, and Spreadtrum's five video libraries (your decision).
5. GPS, modem and camera are left out for now. The old 3.10 trees are a reference, not a base.

## Read in this order

| File | What is in it |
|---|---|
| [01-DECISIONS.md](01-DECISIONS.md) | What you decided, what I decided, and where the first assumptions were wrong |
| [02-KERNEL-STATUS.md](02-KERNEL-STATUS.md) | What the kernel has, what Android 9 needs, what is missing |
| [03-ANDROID-FINDINGS.md](03-ANDROID-FINDINGS.md) | Facts looked up in the LineageOS 16.0 sources, with file names |
| [04-TREES.md](04-TREES.md) | Repositories, branches, paths, manifest, every planned file |
| [05-KERNEL-WORK.md](05-KERNEL-WORK.md) | Kernel tasks K1 to K9, above all the KMS screen driver |
| [06-GRAPHICS.md](06-GRAPHICS.md) | Mesa, gralloc, drm_hwcomposer, buffers and memory |
| [07-VIDEO.md](07-VIDEO.md) | Hardware video with the closed libraries |
| [08-AUDIO.md](08-AUDIO.md) | Audio HAL, routes, headphone detection |
| [09-CONNECTIVITY.md](09-CONNECTIVITY.md) | Wi-Fi, hotspot, USB, tethering, Bluetooth |
| [10-OTHER-HALS.md](10-OTHER-HALS.md) | Lights, vibrator, sensors, battery, keys, security, phone without modem |
| [11-BOOT-STORAGE-MEMORY.md](11-BOOT-STORAGE-MEMORY.md) | Boot image, init, partitions, SELinux, 512 MB of memory |
| [12-BLOBS.md](12-BLOBS.md) | Every closed file, where it comes from, why |
| [13-PHASES.md](13-PHASES.md) | The work in order, with tests and what counts as done |
| [14-TESTING.md](14-TESTING.md) | Emulator, phone, safety rules, logs |
| [15-RISKS.md](15-RISKS.md) | What can go wrong, what is still open |
| [16-BUILDING.md](16-BUILDING.md) | How it is built on the NAS |

## How sure is a statement?

* **Checked**: seen in the source, or measured in the emulator or on a phone.
* **Expected**: follows from the source, not tried.
* **Open**: has to be found out. All of these are listed in 15-RISKS.md.

## The first release must have

Screen, touch, keys, Wi-Fi, sound, charging, storage, **hardware video, Wi-Fi hotspot, USB tethering**.

Planned too, but it does not hold up the release: Bluetooth, sensors, light sleep. Not in the release: calls, SMS, mobile data, camera, GPS, FM radio, deep sleep, Google apps, encryption.
