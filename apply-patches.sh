#!/usr/bin/env bash
# Apply only to the dependency checkouts in the current Android source tree.
set -euo pipefail
device=$(cd "$(dirname "$0")" && pwd -P)
cd "$device/../../.."
repos=(device/samsung/scx30g-common device/samsung/scx35-common
       device/samsung/scx35-common
       kernel/samsung/j13g kernel/samsung/j13g hardware/sprd frameworks/opt/telephony)
patches=("$device/patches/scx30g-common.patch" "$device/patches/scx35-common.patch"
         "$device/patches/scx35-power.patch"
         "$device/patches/kernel.patch"
         "$device/patches/power-supply.patch"
         "$device/patches/sprd-ion.patch"
         "$PWD/device/samsung/scx30g-common/patches/frameworks_opt_telephony.patch")
pending=()
for i in "${!repos[@]}"; do
    repo=${repos[i]}
    patch=${patches[i]}
    if [[ ! -e "$repo/.git" || ! -s "$patch" ]]; then
        echo "Missing checkout or patch for $repo. Check repo sync." >&2
        exit 1
    fi
    if git -C "$repo" apply --reverse --check "$patch" 2>/dev/null; then
        echo "Already applied in $repo"
    else
        git -C "$repo" apply --check "$patch"
        pending+=("$i")
    fi
done
for i in "${pending[@]}"; do
    git -C "${repos[i]}" apply "${patches[i]}"
    echo "Patched ${repos[i]}"
done
