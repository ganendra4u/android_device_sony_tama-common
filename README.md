Copyright (C) 2018 - The LineageOS Project

Common device tree for Sony tama devices
==============

### ROM integration

Existing build wrappers can keep calling
`bash device/sony/tama-common/patches/apply.sh apply` for a read-only
dependency check. `revert` leaves the checkout untouched.

Apollo defaults to file-based encryption on Linux 4.9. Apollo product
configuration automatically prepares init and vold after a sync. Before
lunch, `apply` accepts compatible clean sources. After lunch, `check` verifies
that FBE support is present. See `device/sony/apollo/compat/fbe/README.md`
for details and clean-install requirements.

- `nfc/` supplies the CXD22xx HAL, init service, firmware and FeliCa files.
  `rootdir/` installs `libnfc-nci.conf` and the device permissions.
- `audio/Android.mk` builds the 32-bit and 64-bit Sound Trigger HAL from
  `vendor/qcom/opensource/audio-hal/st-hal`. Keep the legacy Qualcomm source
  checkout available. Only this module uses `-fcommon` for older headers.
- When `hardware/interfaces/light/2.0/Android.bp` is absent, `light/` provides
  the frozen HIDL library used by Sony's camera blobs. The Lineage light
  service remains responsible for controlling the LEDs.
- `BoardConfigCommon.mk` selects `libui.legacy_gralloc` and
  `libui.vendor_legacy_graphic_buffer_layout`. On a different ROM, check
  both options and how libmeminfo handles an absent GPU BPF map. Sony's
  32-bit `libsomc_chokoballpal` allocates only 160 bytes per `GraphicBuffer`.
- Keep the matching `vendor/sony/tama-common` checkout. `extract-files.py`
  routes three EGL calls in `libsomc_chokoballcmn` through the 32-bit
  `libtama_camera_egl` library in `camera/`. This serializes display lookup,
  initialization and termination across Sony's image processing threads.
- For a camera smoke test, toggle the torch several times, then open the
  camera, take a flash photo and switch between front and rear repeatedly.
  Check `adb shell dumpsys media.camera` for provider restarts and logcat
  for `libcameralight` errors or denials on `ires_ua` and `als_power_state`.
