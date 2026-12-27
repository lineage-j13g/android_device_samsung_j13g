# Hardware video

Your decision O5: the closed libraries from the start.

## What exists

| Library | Does | Size |
|---|---|---|
| `libomx_avcdec_hw_sprd.so` | H.264 decoding | 118 KB |
| `libomx_avcenc_hw_sprd.so` | H.264 encoding | 82 KB |
| `libomx_m4vh263dec_hw_sprd.so` | MPEG-4 and H.263 decoding | 43 KB |
| `libomx_m4vh263enc_hw_sprd.so` | MPEG-4 and H.263 encoding | 39 KB |
| `libomx_vpxdec_hw_sprd.so` | VP8 decoding | 42 KB |

Checked: they only need `libc`, `libm`, `libdl`, `liblog`, `libutils`, `libcutils`, `libc++`, have no text relocations, and open `/dev/sprd_vsp` by themselves. The first one decoded H.264 Baseline and High on the phone without a wrong pixel, 2.9 and 3.5 ms a picture at 640x368. The others have never run on 4.19.

They are plain libraries with functions such as `H264DecInit` and `H264DecDecode`. Android needs a wrapper (OMX component) around them.

## The wrapper

The old tree has an open one (about 10,000 lines for this chip, `omx_components` and `libstagefrighthw`), written for Mali's gralloc and the old ION. We cannot use it as it is.

Plan: `hardware/sprd/sc7727s-common/omx`, new and small, with the old code as documentation:

* `libstagefrighthw.so`: the plugin that Android looks for.
* One component per format on AOSP's `SoftVideoDecoderOMXComponent`, so that only the calls into the library are ours.
* Memory: contiguous ION or KMS buffers, and `VSP_MAP_BUFFER` for the codec's address. No old ION calls.
* Output in NV12 or NV21 directly into the window's buffer, without a copy where possible.

**Order:** H.264 decoding, VP8, MPEG-4/H.263, then encoding. For the release, H.264 decoding is required. Encoding has no user as long as there is no camera; screen recording is the only one.

## Boundaries

* Sizes: the codec's limit is asked from the library itself (`H264GetCodecCapability`). Larger or unsupported videos go to Android's software decoders.
* VP9, HEVC and AV1: software only. YouTube in particular may offer VP9; that will be slow. H.264 is listed first in `media_codecs.xml`.
* Protected (DRM) video: only Widevine's software level could be possible, and it needs another closed library. Not planned.
* Android 9 runs codecs in a sandbox (seccomp). The list of allowed system calls is extended in our own file, not in AOSP.

## Tests

1. The existing decoder test (`vt`) against the library built into the ROM.
2. A set of clips per format: every picture's checksum against a software decoder.
3. Broken files: the service may refuse, but not crash or hang.
4. 100 starts and stops, seeking, pausing, turning the screen, 1 hour of playback; memory before and after.
5. Android's own `MediaCodec` tests for size, colour format and end of stream.

## Security, said plainly

The libraries program the hardware directly, and the codec can reach all of the phone's memory. A manipulated video could therefore do more damage than on other phones, and with SELinux permissive (O10) there is no second barrier. That was so on the original firmware too. A build switch `TARGET_SC7727S_VIDEO_BLOBS := false` turns all of it off.
