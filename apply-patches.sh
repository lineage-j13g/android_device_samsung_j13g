#!/usr/bin/env bash
#
# Apply the LineageOS 19.1 source changes the Galaxy J1 3G build needs:
#
#  1. The SM-T560 Preview 2 platform overlays (ART, build, frameworks,
#     Broadcom Wi-Fi HAL, ADB, Bluetooth, init, netd), from the pinned
#     manifest's overlays.json. The scx35-common, hardware/sprd and kernel
#     overlays are skipped: the J1 branches already contain them.
#  2. The J1 patches in patches/<project>/.
#
# Run it once after `repo sync`, from anywhere. Patches that are already
# applied are skipped, so running it again is harmless.
#

set -euo pipefail

DEVICE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOP="$(cd "$DEVICE_DIR/../../.." && pwd)"
OVERLAYS="$TOP/.repo/manifests/overlays.json"

if [[ ! -f "$OVERLAYS" ]]; then
    echo "ERROR: $OVERLAYS not found."
    echo "Initialise the tree with the SM-T560 Preview 2 manifest (see README.md)."
    exit 1
fi

echo "==> SM-T560 Preview 2 platform overlays"
python3 - "$TOP" "$OVERLAYS" <<'EOF'
import hashlib
import json
import subprocess
import sys
from pathlib import Path

top = Path(sys.argv[1])
entries = json.loads(Path(sys.argv[2]).read_text())

# The J1 trees carry these changes already, merged with the J1 work.
skip = {
    "device/samsung/scx35-common",
    "hardware/sprd",
    "kernel/samsung/gtel3g",
}


def git(project, *args, check=True):
    return subprocess.run(["git", "-C", str(project), *args],
                          capture_output=True, text=True, check=check)


failed = False
for entry in entries:
    path = entry["path"]
    if path in skip:
        print(f"    {path}: skipped (in the J1 branch)")
        continue
    project = top / path
    patch = top / entry["patch"]
    if not patch.is_file():
        print(f"ERROR: missing {entry['patch']}")
        failed = True
        continue
    if hashlib.sha256(patch.read_bytes()).hexdigest() != entry["sha256"]:
        print(f"ERROR: unexpected digest for {entry['patch']}")
        failed = True
        continue
    if git(project, "apply", "--reverse", "--check", str(patch),
           check=False).returncode == 0:
        print(f"    {path}: already applied")
        continue
    head = git(project, "rev-parse", "HEAD").stdout.strip()
    if head != entry["base"]:
        print(f"ERROR: {path} is at {head}, expected {entry['base']}")
        failed = True
        continue
    result = git(project, "apply", "--index", "--whitespace=nowarn",
                 str(patch), check=False)
    if result.returncode != 0:
        print(f"ERROR: {path}: the overlay does not apply\n{result.stderr}")
        failed = True
        continue
    print(f"    {path}: applied")

sys.exit(1 if failed else 0)
EOF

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

# Order matters: these apply on top of the Preview 2 overlays.
apply_series build/make build_make
apply_series system/core system_core
apply_series frameworks/base frameworks_base

echo "All j13g source patches applied."
