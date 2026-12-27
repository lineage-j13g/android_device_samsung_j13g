# Sound

## What the kernel offers

An ALSA card with loudspeaker, earpiece, headphones, three microphones and a line input. 16 bit, stereo, 8 to 96 kHz for the interface. All outputs are off at the start. Playback and recording ran on the phone without dropouts.

Mixer names are readable (`Speaker Switch`, `Headphone Switch`, `ADCL Mixer Main Mic Switch`, `DAC Playback Volume` and so on). Samsung's old configuration files do not fit and are not used.

## HAL

AOSP has no general audio HAL for a tinyalsa card with a mixer. So we write `audio.primary.sc7727s` in `sc7727s-common/audio`, based on the plain tinyalsa HALs that Google publishes for reference boards:

* one playback stream, 48 kHz stereo, one capture stream
* routes through `libaudioroute` and a `mixer_paths.xml` in the device tree
* devices: speaker, earpiece, headphones, headset, built-in microphone, headset microphone
* volumes in software, plus fixed safe levels in the mixer
* standby after a few seconds of silence, because an open stream costs power

Not included as long as there is no modem: voice calls. Echo cancellation: Android's software version.

Around it, stock: `android.hardware.audio@2.0-service`, `audio.effect@2.0`, `audio.a2dp.default` for Bluetooth, `audio.usb.default`, `audio.r_submix.default`, and an `audio_policy_configuration.xml` in XML form.

## Needs from the kernel

K4, headphone detection. Without it, sound would never switch to the headphones by itself.

## To watch

* The two loudness limits: the loudspeaker is small. The mixer values of the test script are the upper limit until you have listened.
* The audio driver owns the DMA controller. Nothing else may use it for now.
* The sound modules must be loaded before the audio service starts.

## Tests

Tones on each output, recorded with the microphone and measured; 100 changes between speaker and headphones; music for 1 hour with the screen off; delay measured with the loop from speaker to microphone; and your ears.
