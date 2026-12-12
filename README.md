Copyright (C) 2018 - The LineageOS Project

Common device tree for Sony tama devices
==============

## Dolby Atmos

Dolby Atmos uses the `arrow-13.1_ext` branch of
[`ArrowOS-HK/android_vendor_lunaris_dolby`](https://github.com/ArrowOS-HK/android_vendor_lunaris_dolby/tree/arrow-13.1_ext).
Clone it before building, or sync the dependency declared in the
`xz2c_dcm/arrow.dependencies` file:

```sh
git clone --single-branch --branch arrow-13.1_ext https://github.com/ArrowOS-HK/android_vendor_lunaris_dolby.git vendor/lunaris/dolby
```

The `arrow_xz2c_dcm` product sets `TARGET_USE_DOLBY := true` before inheriting
its device and Arrow configuration. Arrow's `vendor/arrow/config/common.mk`
and `BoardConfigArrow.mk` then include the Dolby product, properties and
SELinux policy. The common tree registers the 32-bit DAP software/hardware
proxy and includes the Dolby AC-3/E-AC-3 codec configuration. The vendor
Dolby manifest must declare `android.hardware.media.c2@1.0::IComponentStore/default1`,
which is the instance registered by the bundled Codec2 service.

Compressed audio offload is disabled in `system.prop` so playback uses the
software DAP path on tama. Keep the audio HAL running as a 32-bit process;
the bundled DAP effects are available only in 32-bit form.

Build the Dolby modules, SELinux tests and merged VINTF files with:

```sh
source build/envsetup.sh
lunch arrow_xz2c_dcm-userdebug
m MODULES-IN-vendor-lunaris-dolby sepolicy_tests treble_sepolicy_tests vendor_manifest.xml framework_compatibility_matrix.device.xml
```

After building and flashing, verify that `org.lunaris.dolby` is installed,
the DMS and Codec2 HALs appear in `adb shell lshal`, and the `dap` proxy is
listed in `adb shell dumpsys media.audio_flinger`. Play audio and check the
Dolby toggle and EQ through the speaker, wired/USB headphones and Bluetooth.
