# Testing

## Emulator

`lineage-j13g/qemu-j13g`, branch `j13g`. It knows the display controller, DSI and panel, sound, both storage controllers, touch, keys, PMIC, battery, the Bluetooth chip, sleep, the cameras and parts of the GPU.

| It can show | It cannot show |
|---|---|
| boot, init, services, HAL loading | speed |
| KMS logic, picture content | voltage, timing and memory bandwidth |
| audio routes and data | how it sounds |
| crashes, leaks, refused accesses | GPU shaders, Wi-Fi beyond the chip ID, USB data |

To be added for this plan: vblank interrupt, second layer, YUV (K1, step a); headphone plug (K4).

Android on the emulator needs patience: two emulated cores and software drawing. A start to the home screen may take very long; time limits in Android's watchdog may have to be raised by property for the emulator only.

## Phone B

1. A new kernel or boot image goes to **RECOVERY** first. Only when it has started there does it go to `KERNEL`.
2. TWRP is always one Odin step away: `twrp-3.7.0-linux-4.19-writable-odin.tar`.
3. `efs`, `prodnv` and the modem partitions are never written. `efs` and `prodnv` are backed up per phone, and the two phones' backups are never mixed.
4. The partition table is not "repaired", even if a tool offers it.
5. Tests that could freeze the phone write their log to the card before each risky step.

## Every delivery

You get: flashable files, one check script that belongs exactly to that build, and short instructions. The script writes one log. It says OK or WRONG per part and hides addresses, serial numbers, network names and phone numbers.

## Logs that help most

| When | What |
|---|---|
| Android does not come up | `adb logcat -b all`, `adb shell dmesg` |
| Phone restarted by itself | `/sys/fs/pstore/` right afterwards, from TWRP |
| Picture wrong | photo, plus `dumpsys SurfaceFlinger` |
| App closes | `adb logcat -b crash` |

## Automatic checks for the trees

`sc7727s-common/tests/check-tree.sh`, run before every delivery:

* no name of the phone in the common tree; no path into the old trees
* every file in the product lists exists, nothing is listed twice
* checksums of all closed files
* HAL manifest against the installed services
* finished boot image: size, ramdisk filled up, four device trees
* size of `system` below the limit
* no personal data in the trees
