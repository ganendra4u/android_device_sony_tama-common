#!/bin/bash
# Read-only compatibility entry point for build wrappers using the old CLI.
set -eu
case "${1:-apply}" in
    apply|check) ;;
    revert) echo 'Tama: no source edits to revert.'; exit 0 ;;
    *) echo "Usage: $0 [apply|check|revert]" >&2; exit 2 ;;
esac

top=${T:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)}
# Before lunch, check Apollo when its tree is present. Other Tama products
# do not require the Apollo platform changes.
target=${TARGET_DEVICE:-${TARGET_PRODUCT:-}}
if [[ $target == apollo || $target == *_apollo ||
      ( -z $target && -f "$top/device/sony/apollo/BoardConfig.mk" ) ]]; then
    case ${APOLLO_ENABLE_FBE-true} in
        true)
            # Before lunch, accept clean sources that Apollo can prepare.
            # Keep explicit checks strict and both modes read-only.
            fbe_mode=check
            if [[ ${1:-apply} == apply && -f "$top/device/sony/apollo/compat/fbe/prepare_fbe.py" ]]; then
                fbe_mode=preflight
            fi
            bash "$top/device/sony/apollo/compat/fbe/platform.sh" "$fbe_mode"
            ;;
        false) echo 'Apollo: FBE disabled by explicit override.' ;;
        *) echo 'Apollo: APOLLO_ENABLE_FBE must be true or false.' >&2; exit 1 ;;
    esac
fi
st=$top/vendor/qcom/opensource/audio-hal/st-hal
if [[ ! -f "$st/sound_trigger_hw.c" || ! -f "$st/sound_trigger_hw.h" ]]; then
    echo "Tama: missing Qualcomm Sound Trigger sources in $st" >&2
    exit 1
fi

# Older vendor checkouts still call Adreno directly from the Sony workers.
camera=$top/vendor/sony/tama-common/proprietary/vendor/lib/libsomc_chokoballcmn.so
if [[ -f "$camera" ]] && ! grep -aFq 'libtama_camera_egl.so' "$camera"; then
    echo 'Tama: sync vendor/sony/tama-common or re-extract the camera libraries with this tree.' >&2
    exit 1
fi

# Other ROM branches may implement these features differently.
ui=$top/frameworks/native/libs/ui/Android.bp
mi=$top/system/memory/libmeminfo/sysmeminfo.cpp
if [[ -f "$ui" ]] && ! grep -q 'LEGACY_GRALLOC' "$ui"; then
    echo 'Tama: check whether this ROM supports the legacy gralloc mapper.' >&2
fi
if [[ -f "$ui" ]] && ! grep -q 'vendor_legacy_graphic_buffer_layout' "$ui"; then
    echo 'Tama: verify that vendor libui fits the Sony camera GraphicBuffer allocation (160 bytes on ARM).' >&2
fi
if [[ -f "$mi" ]] && grep -q 'kBpfGpuMemTotalMap' "$mi" && ! grep -Eq '(access|map\.init)\(kBpfGpuMemTotalMap' "$mi"; then
    echo 'Tama: check how libmeminfo handles a missing GPU BPF map.' >&2
fi
echo 'Tama: dependency check complete. No source files changed.'
