Copyright (C) 2018 - The LineageOS Project

Common device tree for Sony tama devices
==============

### ROM integration

Build the product normally. No patch step is required. Existing build wrappers
can keep calling `bash device/sony/tama-common/patches/apply.sh apply` for a
read-only dependency check. `revert` leaves the checkout untouched.

For optional Apollo file-based encryption on Linux 4.9, see
`device/sony/apollo/compat/fbe/README.md` for the one-time platform restore
and the clean-install requirements. The dependency check stays read-only.

- `nfc/` supplies the CXD22xx HAL, init service, firmware and FeliCa files.
  `rootdir/` installs `libnfc-nci.conf` and the device permissions.
- `audio/Android.mk` builds the 32-bit and 64-bit Sound Trigger HAL from
  `vendor/qcom/opensource/audio-hal/st-hal`. Keep the legacy Qualcomm source
  checkout available. Only this module uses `-fcommon` for older headers.
- When `hardware/interfaces/light/2.0/Android.bp` is absent, `light/` provides
  the frozen HIDL library used by Sony's camera blobs. The Lineage light
  service remains responsible for controlling the LEDs.
- `BoardConfigCommon.mk` selects `libui.legacy_gralloc`. On a different ROM,
  check that libui supports this option and that libmeminfo handles an absent
  GPU BPF map. Both are supported by the Android 17 QPR2 sources used here.
