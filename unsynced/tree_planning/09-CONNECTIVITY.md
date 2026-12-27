# Wi-Fi, hotspot, USB, tethering, Bluetooth

## Wi-Fi

* Driver `brcmfmac`, chip BCM43430 on SDIO, powered through `pwrseq_simple`. Scanning works on the phone in TWRP, connecting in Alpine.
* Android: `android.hardware.wifi@1.0-service` with the fallback library (F4), `wpa_supplicant` with nl80211 and no private library (F5).
* `BOARD_WLAN_DEVICE` stays unset. Set to `bcmdhd`, it would bring the wrong library.
* **Address.** The stock settings file has the same hardware address for every phone. The real one is in `efs`. A small service (`macaddr/`) reads it **read-only** at boot and sets it on `wlan0`. It is never written to a log. If the file is missing, a random local address is kept on `/data`.
* `pwrseq_simple` is a module on purpose, so that the SD card stays `mmcblk1`. Load order in init: SD card first, then this module, then `brcmfmac`.
* If the chip's setup fails, `brcmfmac` crashes the kernel at the next sleep. init unloads it when there is no `wlan0`.

## Hotspot (required for the release)

**The problem.** The stock system has one firmware for normal use (`bcmdhd_sta.bin`, 330 KB) and another for hotspot (`bcmdhd_apsta.bin`, 300 KB). `brcmfmac` loads one file at start. Whether our file can do hotspot is open.

Order of trials, all possible in Alpine **before** any ROM exists:

| Trial | How | If it works |
|---|---|---|
| 1 | `iw list` with today's firmware: is `AP` listed? Then start `hostapd` | Done, nothing to do |
| 2 | Broadcom's/Cypress's free `brcmfmac43430-sdio.bin` from the `linux-firmware` collection | One firmware for everything, and its licence allows passing it on |
| 3 | The stock hotspot firmware, by reloading the driver when the hotspot is switched | Works like stock; our HAL settings need a small service for it |

Trial 2 would be the best outcome: it would also replace a Samsung file.

At the same time as Wi-Fi: Android 9 switches Wi-Fi off for the hotspot, so using both at once is not needed. The internet connection for sharing over Wi-Fi therefore has to come from Bluetooth or USB, because there is no mobile data. **As long as the modem does not work, the hotspot connects devices with each other but has no internet of its own.**

## USB

* Controller `20200000.usb`, configfs. Settings in our `init.sc7727s.usb.rc` with `sys.usb.configfs=2`, so that Android's stock rules (which expect `mtp.gs0`) stay out of the way (F18).
* Modes: charging only, MTP, PTP, tethering, each with and without ADB; accessory.
* ADB and MTP over FunctionFS.
* The serial number shown to the computer comes from Android's property, as usual.
* USB host mode (stick, keyboard): the hardware has no ID pin connected. Not planned.

## Tethering over USB (required for the release)

RNDIS is in the kernel and worked in the emulator and in Alpine. Android 9 creates `rndis.gs4`, takes the interface `rndis0` and does addresses and routing itself. Sharing the phone's Wi-Fi with a computer is the main use, and does not need the modem. The overlay lists `rndis`, `wlan` and `bt-pan` as tetherable.

Hardware offload does not exist here; the CPU routes. Expected to be enough for this Wi-Fi.

## Bluetooth (planned, does not hold up the release)

* Kernel: `hci_uart` with Broadcom support loads `brcm/BCM43430A1.hcd` and shows `hci0`.
* Android: stock `btlinux` HAL (F3). The kernel's own Bluetooth functions are not used, only the raw channel.
* Address: from `efs`, read-only, through `ro.bt.bdaddr_path`.
* Music through `audio.a2dp.default`. Calls over Bluetooth: no, no calls.
* To check: `btlinux` waits for a message that `hci0` has appeared. The module has to be loaded in the right moment.

## Tests

| Test | Counts as passed |
|---|---|
| Wi-Fi: 50 times off and on, 20 reconnections, sleep with Wi-Fi on | none failed |
| Wi-Fi: 1 hour of transfer | no stall, speed noted |
| Hotspot: two devices for 30 minutes | both keep the connection |
| USB: every change of mode, 5 times each, Windows and Linux | recognised each time |
| MTP: 1 GB there and back | checksums equal |
| Tethering: computer online through the phone's Wi-Fi for 30 minutes | no break |
| Bluetooth: pair, 1 hour of music | no dropouts worth mentioning |

No network names, addresses or serial numbers in any log.
