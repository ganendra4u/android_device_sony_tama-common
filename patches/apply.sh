#!/bin/bash
# Read-only compatibility entry point for build wrappers using the old CLI.
set -eu
case "${1:-apply}" in
    apply|check) ;;
    revert) echo 'Tama: no source edits to revert.'; exit 0 ;;
    *) echo "Usage: $0 [apply|check|revert]" >&2; exit 2 ;;
esac

top=${T:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)}
if [[ ${APOLLO_ENABLE_FBE:-false} == true ]]; then
    bash "$top/device/sony/apollo/compat/fbe/platform.sh" check
fi
st=$top/vendor/qcom/opensource/audio-hal/st-hal
if [[ ! -f "$st/sound_trigger_hw.c" || ! -f "$st/sound_trigger_hw.h" ]]; then
    echo "Tama: missing Qualcomm Sound Trigger sources in $st" >&2
    exit 1
fi

# Other ROM branches may implement these features differently.
ui=$top/frameworks/native/libs/ui/Android.bp
mi=$top/system/memory/libmeminfo/sysmeminfo.cpp
if [[ -f "$ui" ]] && ! grep -q 'LEGACY_GRALLOC' "$ui"; then
    echo 'Tama: check whether this ROM supports the legacy gralloc mapper.' >&2
fi
if [[ -f "$mi" ]] && grep -q 'kBpfGpuMemTotalMap' "$mi" && ! grep -q 'access(kBpfGpuMemTotalMap' "$mi"; then
    echo 'Tama: check how libmeminfo handles a missing GPU BPF map.' >&2
fi
echo 'Tama: dependency check complete. No source files changed.'
