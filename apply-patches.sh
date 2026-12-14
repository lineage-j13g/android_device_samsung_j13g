#!/usr/bin/env bash

set -euo pipefail

DEVICE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOP="$(cd "$DEVICE_DIR/../../.." && pwd)"

apply_series() {
    local project="$1"
    local directory="$2"
    local patch
    local patches=()

    shopt -s nullglob
    patches=("$DEVICE_DIR/patches/$directory"/*.patch)
    shopt -u nullglob

    for patch in "${patches[@]}"; do
        echo "==> $project: $(basename "$patch")"

        if git -C "$TOP/$project" apply \
            --reverse --check "$patch" >/dev/null 2>&1; then
            echo "    already applied"
        elif git -C "$TOP/$project" apply \
            --check "$patch" >/dev/null 2>&1; then
            git -C "$TOP/$project" apply "$patch"
        else
            echo "ERROR: patch does not apply cleanly"
            echo "Project: $project"
            echo "Patch:   $patch"
            exit 1
        fi
    done
}

apply_series build/make build_make
apply_series frameworks/base frameworks_base
apply_series frameworks/av frameworks_av
apply_series frameworks/native frameworks_native
apply_series system/core system_core
apply_series external/wpa_supplicant_8 external_wpa_supplicant_8
apply_series packages/apps/Snap packages_apps_Snap
apply_series hardware/broadcom/wlan hardware_broadcom_wlan
python3 "$DEVICE_DIR/tools/prepare-erofs-utils.py" "$TOP/external/erofs-utils/Android.bp"

echo "All j13g source patches applied."
