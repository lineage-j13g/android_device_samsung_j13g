#!/usr/bin/env bash
#
# Apply every LineageOS 19.1 source change the Galaxy J1 3G build needs.
#
# All patches live in this device tree (patches/<project>/), so a plain
# LineageOS 19.1 checkout plus the J1 local manifest (j13g.xml) is enough:
#
#  * the SM-T560 Preview 2 platform patches (ART, build, frameworks/av,
#    frameworks/base, frameworks/native, Broadcom Wi-Fi HAL, ADB, Bluetooth,
#    system/core, netd),
#  * the changes from the Preview 2 forks (LineageOS interfaces, Settings,
#    SetupWizard, bpf, libhidl, vold),
#  * the J1 patches, numbered after the Preview 2 ones.
#
# The patches were made against the LineageOS 19.1 branch heads and AOSP
# android-12.1.0_r22, which is what `repo sync` of lineage-19.1 checks out.
# Run this once after `repo sync`; patches that are already applied are
# skipped, so running it again is harmless.
#

set -euo pipefail

DEVICE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOP="$(cd "$DEVICE_DIR/../../.." && pwd)"

apply_series() {
    local project="$1"
    local directory="$2"
    local patch
    local patches=()

    if [[ ! -d "$TOP/$project" ]]; then
        echo "ERROR: $project is missing from the checkout"
        exit 1
    fi

    shopt -s nullglob
    patches=("$DEVICE_DIR/patches/$directory"/*.patch)
    shopt -u nullglob

    # A later patch in a series can change lines an earlier one added
    # (system/core 0002 does), so an earlier patch may no longer reverse-apply
    # once the series is in. Find the last patch that is already applied and
    # treat everything before it as applied too.
    local first=0 i
    for ((i = ${#patches[@]} - 1; i >= 0; i--)); do
        if git -C "$TOP/$project" apply \
            --reverse --check "${patches[$i]}" >/dev/null 2>&1; then
            first=$((i + 1))
            break
        fi
    done

    for ((i = 0; i < ${#patches[@]}; i++)); do
        patch="${patches[$i]}"
        echo "==> $project: $(basename "$patch")"

        if ((i < first)); then
            echo "    already applied"
        elif git -C "$TOP/$project" apply \
            --check "$patch" >/dev/null 2>&1; then
            git -C "$TOP/$project" apply --whitespace=nowarn "$patch"
        else
            echo "ERROR: patch does not apply cleanly"
            echo "Project: $project"
            echo "Patch:   $patch"
            exit 1
        fi
    done
}

# Preview 2 platform patches (+ J1 patches on top where numbered 0002+).
apply_series art art
apply_series build/make build_make
apply_series frameworks/av frameworks_av
apply_series frameworks/base frameworks_base
apply_series frameworks/native frameworks_native
apply_series hardware/broadcom/wlan hardware_broadcom_wlan
apply_series packages/modules/adb packages_modules_adb
apply_series system/bt system_bt
apply_series system/core system_core
apply_series system/netd system_netd

# Changes from the Preview 2 forks of these projects.
apply_series hardware/lineage/interfaces hardware_lineage_interfaces
apply_series packages/apps/Settings packages_apps_Settings
apply_series packages/apps/SetupWizard packages_apps_SetupWizard
apply_series system/bpf system_bpf
apply_series system/libhidl system_libhidl
apply_series system/vold system_vold

# Fixes from later upstream releases.
apply_series external/minijail external_minijail

echo "All j13g source patches applied."
