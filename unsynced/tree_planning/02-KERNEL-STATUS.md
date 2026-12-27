# Kernel status against what Android 9 needs

Kernel: `lineage-j13g/android_kernel_samsung_j13g`, branch `android-4.19`, `825183162b89` (4.19.325, 78 commits on Google's `deprecated/android-4.19-stable`).

## Hardware

| Part | Kernel interface | Seen on the phone | Android can use it directly? |
|---|---|---|---|
| Screen | `/dev/graphics/fb0` (`sprd-scx30g-fb`) | yes | **No. Needs KMS (K1)** |
| GPU | DRM render node, `lima`, Mali-400 with **one** pixel core | yes | With Mesa and shared buffers |
| Backlight | `/sys/class/backlight/panel` | yes | Small HAL |
| Touch | input `sec_touchscreen` | yes | Yes |
| Keys | inputs `sci-keypad` and GPIO keys; touch keys send 254 and Back | yes | Yes, with key layout files |
| eMMC, microSD | mmc, ext4, f2fs, vfat, exFAT | yes (exFAT only in memory) | Yes |
| Battery, charger | `power_supply` `battery` and `usb` | yes | Yes |
| USB device | dwc2, configfs | yes (ADB) | Yes |
| Sound | ALSA card, 48 kHz stereo and others | yes | **Small HAL** |
| Headphone plug | nothing | - | **No. Needs K4** |
| Wi-Fi | `brcmfmac`, nl80211 | scan and connect | Yes |
| Hotspot | `brcmfmac` | never tried | Open |
| Bluetooth | `hci_uart` with Broadcom support, `hci0` | yes | Yes (`btlinux`) |
| Video codec | `/dev/sprd_vsp`, vendor interface | H.264 decoding, 90 of 90 pictures right | Closed libraries and our wrapper |
| Vibrator | LED `vibrator`, `duration`, `activate` | yes | Almost: `state` is missing (K3) |
| Torch | LED `torch`, 0 to 11 | yes | Only with a camera HAL or own app |
| Motion, proximity | IIO, read on request | yes | **Small HAL** |
| Clock, alarm | RTC with `wakealarm` | yes | Yes |
| Sleep | suspend-to-idle | yes, about -89 mA | Yes, but saves little |
| Deep sleep | in the kernel, not proven | step 0 ran, no more | Not in the release |
| CPU speed | `cpufreq-dt`, `schedutil`, 768 to 1200 MHz | yes | Yes, no power HAL needed |
| Heat protection | thermal zones | yes | Kernel does it alone |
| Modem | `sprd-sipc`, answers, radio does not start | partly | Left out |
| Cameras | V4L2, both take pictures | yes | Left out (needs a camera HAL) |
| GPS | power and serial port | chip answers | Left out (needs a closed daemon) |

## Kernel options

Compared with `kernel/configs/android-base.config` and `android-recommended.config` of our tree.

**Already right:** binder with `binder,hwbinder,vndbinder`, ashmem, ION with system and CMA heap, cgroups, cpusets, memory cgroup, PSI, eBPF with cgroup support and `xt_bpf`, seccomp, SELinux, FUSE, uinput, FunctionFS, RNDIS, accessory, TUN, IPsec, pstore with ramoops, zram.

**To switch on in `sprd_android.config`:**

| Option | For |
|---|---|
| `INET_DIAG_DESTROY` | closing connections when the network changes |
| `NET_SCH_HTB`, `NET_CLS_U32`, `NET_EMATCH`, `NET_EMATCH_U32` | netd's rate limits |
| `QUOTA`, `QUOTA_NETLINK_SUPPORT`, `QFMT_V2` | storage use per app |
| `UID_SYS_STATS` (with `TASKSTATS`, `TASK_IO_ACCOUNTING`) | battery statistics. The driver is in our tree |
| `USB_CONFIGFS_UEVENT` | Android learns that a computer is connected. The code is in our tree |
| `PPP` and its parts | VPN types that Settings offers |
| `NETFILTER_XT_MATCH_QUOTA2` | data limits. netd uses it for every limit. The code is in our tree |
| `HARDENED_USERCOPY` | safety |
| `HID_*` for common keyboards, mice, gamepads | Bluetooth accessories |
| `USB_CONFIGFS_F_MIDI`, `SND_USB_AUDIO` | optional |

**Does not matter:** the options marked arm64 only (`ARMV8_DEPRECATED`, `CP15_BARRIER_EMULATION`, `RANDOMIZE_BASE` and so on).

**Not in 4.19, with a replacement in Android 9:**

| Missing | Android 9 does |
|---|---|
| in-kernel low memory killer | `lmkd` in user space, by memory pressure |
| `xt_qtaguid` | eBPF, if D3 is respected |
| `sdcardfs` | FUSE `sdcard`, slower but complete |
| `f_mtp` | MTP over FunctionFS, with our own init file |
| schedtune | nothing; its groups are simply missing |

`RT_GROUP_SCHED` is on. init gives the cpu groups their real-time share at the root only, so real-time threads in subgroups could fail. Expected fix: switch it off in `sprd_android.config`. Checked in P3.
