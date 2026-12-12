Copyright (C) 2018 - The LineageOS Project

Common device tree for Sony tama devices
==============

## Dolby Atmos

The common product includes Dolby Atmos from the `dolby` branch of
[`k4ngcaribug/vendor_extra`](https://github.com/k4ngcaribug/vendor_extra/tree/dolby).
Clone it at the path expected by its product makefile before building:

```sh
git clone --single-branch --branch dolby https://github.com/k4ngcaribug/vendor_extra.git vendor/dolby/ds
```

The `arrow_xz2c_dcm` product inherits this configuration through `device.mk`.
The software DAP effect requires compressed audio offload to be disabled.
The bundle's optional Dolby OMX decoders are not advertised by this tree;
they also require support for loading `libstagefrightdolby.so` in the media
framework.
