#!/usr/bin/env bash
# Run from a computer with adb after reproducing the issues. No root required.
set -eu
umask 077
adb get-state >/dev/null
out=$(mktemp ./j13g-diag-XXXXXXXX)
section() {
    printf '\n--- %s ---\n' "$1"
    shift
    adb shell "$@" 2>&1 || echo 'Unavailable'
}
{
    section Build getprop ro.build.display.id
    section Security getenforce
    section CameraNodes 'ls -lZ /dev/sprd_isp /dev/sprd_sensor /dev/video0 /sys/class/camera/rear/rear_flash /system/lib/hw/camera.sc8830.so /system/lib/libmemoryheapion.so'
    section CameraService 'dumpsys media.camera | head -n 25'
    section Graphics 'dumpsys SurfaceFlinger | grep -iE "GLES:|HWC version|HWComposer|Hardware Composer|composition type|refresh-rate|vsync period|h/w composer" | head -n 25'
    section Memory 'grep -E "^(MemTotal|MemFree|MemAvailable|SwapTotal|SwapFree|Cached):" /proc/meminfo; cat /proc/swaps'
    section Storage 'df /data /storage/emulated/0; sm list-volumes all'
    section Files 'pm path com.android.documentsui; pm path com.android.externalstorage; pm path com.android.providers.downloads'
    section Crashes 'logcat -b crash -d -t 150'
    section Events 'logcat -b main -b system -d -t 3000 | grep -iE "camera|flashlight|sprd_isp|sprd_sensor|cannot locate symbol|dlopen failed|documentsui|externalstorage|StorageManager|hwcomposer|gralloc|lowmemorykiller|avc: denied" | tail -n 250'
} >"$out"
echo "Review $out for private information before sharing."
