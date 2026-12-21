#!/bin/bash
#
# This file is part of the OrangeFox Recovery Project
# Copyright (C) 2020-2026 The OrangeFox Recovery Project
#
# OrangeFox is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# any later version.
#
# OrangeFox is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU General Public License for more details.
#
# This software is released under GPL version 3 or any later version.
# See <http://www.gnu.org/licenses/>.
#
# Please maintain this if you use this script or any part of it.
#

device_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
workspace_root="$(cd "${device_dir}/../../.." && pwd)"

export ALLOW_MISSING_DEPENDENCIES=true
export FOX_BUILD_DEVICE=X6885
export FOX_VIRTUAL_AB_DEVICE=1
export FOX_VENDOR_BOOT_RECOVERY=1
export FOX_INSTALLER_VENDOR_BOOT_RAMDISK_INSTALL=0
unset FOX_VENDOR_BOOT_POSTPROCESS_SCRIPT FOX_REFERENCE_VENDOR_BOOT_IMAGE
unset FOX_USE_DMSETUP
export FOX_MISCELLANEOUS_ROOT_DIRECTORY=/external_sd

# Compression binaries and tools
export FOX_USE_BASH_SHELL=1
export FOX_USE_NANO_EDITOR=1
export FOX_USE_TAR_BINARY=1
export FOX_USE_LZ4_BINARY=1
export FOX_USE_SED_BINARY=1
export FOX_USE_XZ_UTILS=1
export FOX_USE_ZSTD_BINARY=1
export FOX_ENABLE_APP_MANAGER=1
export FOX_USE_BUSYBOX_BINARY=1
export FOX_USE_GREP_BINARY=1

# Fox settings
export FOX_ALLOW_EARLY_SETTINGS_LOAD=1
export FOX_RESET_SETTINGS="disabled"

if ! command -v patch >/dev/null 2>&1; then
    echo "[X6885] command 'patch' is missing"
    return 1
fi

_patch_cmd() {
    (cd "${workspace_root}" && patch -p1 --batch --no-backup-if-mismatch "$@" </dev/null)
}

_failed_patches=""
_applied_count=0
_already_count=0

for _patch in "${device_dir}"/patches/*.patch; do
    [ -f "${_patch}" ] || continue
    _pname="$(basename "${_patch}")"
    if _patch_cmd -N --dry-run --silent -i "${_patch}" >/dev/null 2>&1; then
        if _patch_cmd -N --silent -i "${_patch}"; then
            echo "[X6885] Applied ${_pname}."
            _applied_count=$((_applied_count + 1))
        else
            echo "[X6885] Failed to apply ${_pname}."
            _failed_patches="${_failed_patches} ${_pname}"
        fi
    elif _patch_cmd -R --dry-run --silent -i "${_patch}" >/dev/null 2>&1; then
        echo "[X6885] Already applied ${_pname}."
        _already_count=$((_already_count + 1))
    else
        echo "[X6885] Patch does not match the source tree: ${_pname}, skipped."
        _failed_patches="${_failed_patches} ${_pname}"
    fi
done

echo "[X6885] Patch summary: ${_applied_count} applied, ${_already_count} already present."
if [ -n "${_failed_patches}" ]; then
    echo "[X6885] ==== PATCHES NOT APPLIED:${_failed_patches} ===="
fi

unset -f _patch_cmd
unset device_dir workspace_root _patch _pname _failed_patches _applied_count _already_count
return 0 2>/dev/null || exit 0
