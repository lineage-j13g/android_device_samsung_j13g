# The other HALs

| HAL | Solution | Own code |
|---|---|---|
| Health 2.0 | stock service; finds `battery` and `usb` in `power_supply` by itself | none |
| Charging screen | stock `charger` | none |
| Vibrator 1.0 | stock service and stock module, after K3 | none |
| Lights 2.0 | `android.hardware.light@2.0-service.sc7727s`: backlight only. The phone has no notification light, the touch keys are not lit | about 100 lines |
| Sensors 1.0 | stock service with our module `sensors.sc7727s`: accelerometer (K2HH) and proximity (CM36672P) through IIO | about 500 lines |
| Keymaster | stock default service in software | none |
| Gatekeeper | none; Android's software version steps in | none |
| Power | none. `schedutil` decides alone | none |
| Thermal | none; the kernel protects itself | none |
| Memtrack | none at first. Lima offers no numbers per app | none |
| DRM (protected content) | ClearKey only | none |
| Camera | left out | - |
| GPS | left out | - |
| Radio | left out, see below | - |

## Sensors

Reads `in_accel_x_raw` and so on at the asked rate, 5 to 50 times a second, and turns the axes according to the driver's mounting matrix. Orientation comes from Android's software. No compass, no gyroscope, no light sensor on this phone; so no automatic brightness.

## Keys

| Key | Reported by | Android |
|---|---|---|
| Power, Volume Down | GPIO keys | stock |
| Volume Up, Home | `sci-keypad` | stock |
| Touch key left | 254 | `APP_SWITCH` in our key layout |
| Touch key right | Back | `BACK` |
| Flip cover | hall sensor | `SW_LID`, screen off when closed; optional |

The touch keys do the same job as an on-screen navigation bar, so the bar is off (`qemu.hw.mainkeys=1`).

## A phone without a modem (O6)

You want Android to present itself as a phone. The dialer, messages and SIM settings are therefore included, and the telephony feature is declared.

* No radio HAL and no `rild` is installed.
* The overlay's network list leaves out `mobile`. Android's radio code then does not search for a modem (F8), instead of asking every 4 seconds (F9).
* Expected: no signal bars, "No service", the dialer opens but cannot call.
* **Emergency calls do not work either.** The lock screen still shows the button. The release notes must say so clearly, and the first start should too if that is possible without a patch.
* When the modem works one day, a radio HAL and the network list are added. Nothing has to be torn out.

If it turns out in P3 that Android gets stuck without a radio HAL, a tiny open one that answers "radio not available" to everything is the way out.

## Left out for now

| Part | What it would take |
|---|---|
| Modem | radio start in the kernel project (open), then a radio HAL. The phone is also network-locked; that needs the original network's SIM or that operator's unlock code |
| Camera | a V4L2 camera HAL for finished YUV pictures and JPEG in software. The sensor settings are closed files |
| GPS | Broadcom's closed `gpsd` and its HAL |
| Deep sleep | `deepcheck.sh` on the current kernel |

The drivers for these exist and stay switched off or unloaded in Android.
