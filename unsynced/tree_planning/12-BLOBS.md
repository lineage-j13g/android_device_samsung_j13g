# Closed files

The complete list. A file that is not here does not go into the ROM.

| File | From | Goes to | For | Condition |
|---|---|---|---|---|
| Wi-Fi firmware (`bcmdhd_sta.bin`, 7.10.67.1) | stock system | `/vendor/firmware/brcm/brcmfmac43430-sdio.bin` | Wi-Fi | may be replaced by the free one from `linux-firmware` (09) |
| Wi-Fi board settings (`nvram_net.txt`) | stock system | `/vendor/firmware/brcm/brcmfmac43430-sdio.txt` | Wi-Fi | board-specific, always needed. Contains a dummy address |
| Hotspot firmware (`bcmdhd_apsta.bin`) | stock system | `/vendor/firmware/brcm/` | hotspot | only if trial 3 in 09 is needed |
| Bluetooth patch (`BCM43430A1...hcd`) | stock system | `/vendor/firmware/brcm/BCM43430A1.hcd` | Bluetooth | |
| `libomx_avcdec_hw_sprd.so` | stock system | `/vendor/lib/` | H.264 decoding | O5 |
| `libomx_avcenc_hw_sprd.so` | stock system | `/vendor/lib/` | H.264 encoding | O5 |
| `libomx_m4vh263dec_hw_sprd.so` | stock system | `/vendor/lib/` | MPEG-4, H.263 | O5 |
| `libomx_m4vh263enc_hw_sprd.so` | stock system | `/vendor/lib/` | MPEG-4, H.263 | O5 |
| `libomx_vpxdec_hw_sprd.so` | stock system | `/vendor/lib/` | VP8 decoding | O5 |
| `regulatory.db`, `regulatory.db.p7s` | `wireless-regdb`, free | `/vendor/firmware/` | allowed Wi-Fi channels | not closed, listed for completeness |

There is **no** video firmware file. The codec needs none.

## Not taken from the old vendor tree

Mali driver, camera, sensors and GPS libraries, radio programs (`at_distributor`, `phoneserver`, `nvitemd` and others), `macloader`, AAC and MP3 decoders, audio settings.

## Rules

* Each file has its SHA-1 and origin in `proprietary-files.txt`; the build stops if one does not match.
* Camera sensor settings (`sr541.fw`, `sr200pc20.fw`) stay out, as the camera is left out.
* Nothing closed goes into the kernel, `device` or `sc7727s-common`.
* Never in any repository: `efs`, `prodnv`, IMEI, addresses, serial numbers, Samsung's service documents.
* These files belong to their makers. They are already public in the old vendor repository; that does not make them free.
