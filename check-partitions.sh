#!/usr/bin/env bash
# Read sizes from an SM-J100H in recovery. No partitions are mounted or written.
set -euo pipefail
cd "$(dirname "$0")"
base=/dev/block/platform/sprd-sdhci.3/by-name
failed=0
for entry in KERNEL:BOOT RECOVERY:RECOVERY system:SYSTEM userdata:USERDATA CSC:CACHE efs prodnv HIDDEN; do
    label=${entry%:*}
    size=$(adb shell "blockdev --getsize64 $base/$label" | tr -d '\r') || size=
    if [[ ! $size =~ ^[0-9]+$ ]]; then
        if [[ $label == prodnv || $label == HIDDEN ]]; then
            echo "$label unavailable (optional)"
        else
            echo "Cannot read $base/$label. Check recovery, adb and blockdev." >&2
            failed=1
        fi
        continue
    fi
    if [[ $entry != *:* ]]; then
        echo "$label $size bytes"
        continue
    fi
    key="BOARD_${entry#*:}IMAGE_PARTITION_SIZE"
    limit=$(awk -v key="$key" '$1 == key { print $3 }' BoardConfig.mk)
    printf '%-10s %12s bytes, configured %s\n' "$label" "$size" "$limit"
    if [[ ! $limit =~ ^[0-9]+$ ]] || (( size < limit )); then
        echo "Check $key before building or flashing" >&2
        failed=1
    fi
done
exit "$failed"
