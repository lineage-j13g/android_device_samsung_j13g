#!/bin/bash
#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

set -e

DEVICE=j13g
VENDOR=samsung

MY_DIR="${BASH_SOURCE%/*}"
if [[ ! -d "${MY_DIR}" ]]; then
    MY_DIR="${PWD}"
fi

LINEAGE_ROOT="${MY_DIR}/../../.."

HELPER="${LINEAGE_ROOT}/vendor/lineage/build/tools/extract_utils.sh"

if [ ! -f "${HELPER}" ]; then
    echo "Unable to find extract_utils.sh at ${HELPER}"
    exit 1
fi

. "${HELPER}"


find_patchelf()
{
    if command -v patchelf >/dev/null 2>&1; then
        command -v patchelf
        return 0
    fi

    local TOOL

    TOOL="$(
        find "${LINEAGE_ROOT}/prebuilts" \
            -type f \
            -name 'patchelf' \
            -perm -111 \
            -print \
            -quit \
            2>/dev/null
    )"

    if [ -n "${TOOL}" ]; then
        echo "${TOOL}"
        return 0
    fi

    echo "ERROR: patchelf not found" >&2
    return 1
}


has_needed()
{
    local FILE="${1}"
    local LIB="${2}"

    LC_ALL=C readelf -d "${FILE}" 2>/dev/null |
        grep -F 'NEEDED' |
        grep -Fq "[${LIB}]"
}


must()
{
    "$@"
    local RC=$?

    if [ "${RC}" -ne 0 ]; then
        echo "ERROR: command failed (${RC}): $*" >&2
        exit "${RC}"
    fi
}


blob_fixup()
{
    local BLOB="${1}"
    local FILE="${2}"

    case "${BLOB}" in

        lib/egl/libGLES_mali.so)
            #
            # Shared scx35 Mali r4p1 (T561 stock build "r403"):
            #
            #   /system/lib/libboost.so
            #       -> /vendor/lib/libboost.so
            #
            #   framebuffer numBuffers
            #       -> force 3
            #
            must python3 \
                "${MY_DIR}/blob-patches/patch-mali.py" \
                "${FILE}"
            ;;


        lib/hw/camera.vendor.sc8830.so)
            local PATCHELF_BIN
            local HAD_SKIA=false

            PATCHELF_BIN="$(find_patchelf)" || exit 1

            echo \
                "  camera: using $("${PATCHELF_BIN}" --version)"

            #
            # This is the J1 (SM-J100H) camera HAL.  Like the T561 one
            # it links against libskia.so.
            # Android 9 vendor HAL does not need it.
            #
            if has_needed "${FILE}" "libskia.so"; then
                HAD_SKIA=true

                echo \
                    "  camera: removing libskia.so"

                must "${PATCHELF_BIN}" \
                    --remove-needed libskia.so \
                    "${FILE}"
            else
                echo \
                    "  camera: libskia.so already removed"
            fi

            #
            # The stock camera HAL does not contain a direct
            # MemoryHeapIon DT_NEEDED entry.
            #
            # Add our private legacy implementation.
            #
            # Also support the intermediate historical state
            # which used libmemoryheapion.so directly.
            #
            if has_needed \
                    "${FILE}" \
                    "libmemoryheapion_sprd_legacy.so"; then

                echo \
                    "  camera: legacy MemoryHeapIon already present"

            elif has_needed \
                    "${FILE}" \
                    "libmemoryheapion.so"; then

                echo \
                    "  camera: replacing libmemoryheapion.so"

                must "${PATCHELF_BIN}" \
                    --replace-needed \
                    libmemoryheapion.so \
                    libmemoryheapion_sprd_legacy.so \
                    "${FILE}"

            elif [ "${HAD_SKIA}" = true ]; then

                echo \
                    "  camera: adding legacy MemoryHeapIon dependency"

                must "${PATCHELF_BIN}" \
                    --add-needed \
                    libmemoryheapion_sprd_legacy.so \
                    "${FILE}"

            else
                echo \
                    "ERROR: unexpected camera MemoryHeapIon state" \
                    >&2

                LC_ALL=C readelf -d "${FILE}" |
                    grep NEEDED >&2 || true

                exit 1
            fi

            #
            # gtel3g also patches the T561 HAL to force two DCAM
            # preview buffers for the legacy raw recording path
            # (patch-camera.py).  Its byte patterns do not exist in the
            # J1 HAL, which is a different build; an equivalent patch,
            # if J1 recording needs one, has to be found on device.
            #

            #
            # Final validation.
            #
            if has_needed "${FILE}" "libskia.so"; then
                echo \
                    "ERROR: camera still depends on libskia.so" \
                    >&2

                exit 1
            fi

            if ! has_needed \
                    "${FILE}" \
                    "libmemoryheapion_sprd_legacy.so"; then

                echo \
                    "ERROR: camera legacy MemoryHeapIon dependency missing" \
                    >&2

                exit 1
            fi

            echo \
                "  camera: ELF compatibility fixups OK"
            ;;


        bin/engpc|\
        bin/gpsd|\
        lib/hw/gps.default.so)

            must python3 \
                "${MY_DIR}/blob-patches/patch-legacy-vendor-paths.py" \
                "${BLOB}" \
                "${FILE}"
            ;;

    esac
}


#
# Arguments:
#
#   ./extract-files.sh /path/to/sm-t561-system /path/to/sm-j100h-system
#       proprietary-files.txt (shared scx35 blobs) from an unpacked
#       SM-T561 stock system, proprietary-files-j13g.txt from an
#       unpacked SM-J100H stock system
#
#   ./extract-files.sh /path/to/sm-t561-system adb
#       J1 blobs from a connected J1 through adb
#
#   ./extract-files.sh --kang ... | --no-cleanup ... | --section NAME ...
#

SOURCES=()
CLEAN_VENDOR=true
EXTRACT_ARGS=()

while [ "$#" -gt 0 ]; do
    case "${1}" in

        -n|--no-cleanup)
            CLEAN_VENDOR=false
            ;;

        -k|--kang)
            EXTRACT_ARGS+=("${1}")
            ;;

        -s|--section)
            if [ "$#" -lt 2 ]; then
                echo "ERROR: --section requires a section name"
                exit 1
            fi

            EXTRACT_ARGS+=("${1}" "${2}")
            CLEAN_VENDOR=false
            shift
            ;;

        -*)
            echo "ERROR: unknown option: ${1}"
            exit 1
            ;;

        *)
            SOURCES+=("${1}")
            ;;

    esac

    shift
done


setup_vendor \
    "${DEVICE}" \
    "${VENDOR}" \
    "${LINEAGE_ROOT}" \
    false \
    "${CLEAN_VENDOR}"


if [ "${#SOURCES[@]}" -ne 2 ]; then
    echo "usage: $0 [options] <sm-t561-system> <sm-j100h-system|adb>" >&2
    exit 1
fi

extract \
    "${MY_DIR}/proprietary-files.txt" \
    "${SOURCES[0]}" \
    "${EXTRACT_ARGS[@]}"

extract \
    "${MY_DIR}/proprietary-files-j13g.txt" \
    "${SOURCES[1]}" \
    "${EXTRACT_ARGS[@]}"


"${MY_DIR}/setup-makefiles.sh"
