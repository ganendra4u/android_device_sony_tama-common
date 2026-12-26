# SPDX-License-Identifier: Apache-2.0

# Included by tama-common/Android.mk only for Tama products. Use the ROM's
# Qualcomm sources and NOTICE without changing the shared st-hal checkout.
tama_audio_path := $(call my-dir)
LOCAL_PATH := vendor/qcom/opensource/audio-hal/st-hal

include $(CLEAR_VARS)
LOCAL_MODULE := sound_trigger.primary.$(TARGET_BOARD_PLATFORM)
LOCAL_MODULE_OWNER := qti
LOCAL_VENDOR_MODULE := true
LOCAL_MODULE_RELATIVE_PATH := hw
LOCAL_MULTILIB := both

LOCAL_SRC_FILES := \
    sound_trigger_hw.c \
    sound_trigger_platform.c \
    st_session.c \
    st_hw_session_lsm.c \
    st_hw_session_gcs.c \
    st_hw_common.c \
    st_buffering.c

LOCAL_C_INCLUDES := $(LOCAL_PATH)/st_extn
LOCAL_CFLAGS := -Wall -Werror -D_ANDROID_ -DST_SUPPORT_GET_MODEL_STATE \
    -DSOUND_TRIGGER_PLATFORM=$(TARGET_BOARD_PLATFORM)
# Older sound_trigger_hw.h defines dbg_trace_max_lab_reads in every C unit.
# Coalesce tentative definitions only within this HAL.
LOCAL_CONLYFLAGS := -fcommon

ifeq ($(AUDIO_FEATURE_ENABLED_KEEP_ALIVE),true)
LOCAL_CFLAGS += -DUSE_KEEP_ALIVE
endif
ifeq ($(SOUND_TRIGGER_FEATURE_LPMA_ENABLED),true)
LOCAL_CFLAGS += -DST_LMPA_EXTN_ENABLED
LOCAL_SRC_FILES += st_extn/st_hw_lpma_extn.c
endif
ifeq ($(BOARD_SUPPORTS_QSTHW_API),true)
LOCAL_CFLAGS += -DST_EXTN_ENABLED
LOCAL_SRC_FILES += st_extn/st_hw_extn.c st_extn/st_hw_extn_intf.c
endif
ifeq ($(BOARD_SUPPORTS_SOUND_TRIGGER_CPU_AFFINITY_SET),true)
LOCAL_CFLAGS += -D_GNU_SOURCE -DSOUND_TRIGGER_CPU_AFFINITY_SET
endif
ifeq ($(AUDIO_FEATURE_ENABLED_SVA_MULTI_STAGE),true)
LOCAL_CFLAGS += -DST_MULTI_STAGE_ENABLED
LOCAL_C_INCLUDES += $(LOCAL_PATH)/ext_headers
LOCAL_SRC_FILES += st_second_stage.c
endif

LOCAL_HEADER_LIBRARIES := audio_kernel_headers libhardware_headers libsystem_headers
LOCAL_SHARED_LIBRARIES := \
    liblog \
    libcutils \
    libtinyalsa \
    libaudioroute \
    libdl \
    libexpat \
    libhardware_legacy
include $(BUILD_SHARED_LIBRARY)

LOCAL_PATH := $(tama_audio_path)
tama_audio_path :=
