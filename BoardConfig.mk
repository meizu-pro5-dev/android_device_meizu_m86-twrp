#
# Copyright (C) 2026 Meizu PRO 5 Mainline Project
# SPDX-License-Identifier: Apache-2.0
#
# Meizu PRO 5 (m86 / Exynos 7420) TWRP 12.1 BoardConfig
#

DEVICE_PATH := device/meizu/m86

# Allow minimal-manifest-twrp to build without full AOSP system tree
ALLOW_MISSING_DEPENDENCIES := true

# Architecture (Exynos 7420: ARMv8.0 4x Cortex-A57 + 4x Cortex-A53, 4 KiB pages)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := cortex-a53
TARGET_CPU_VARIANT_RUNTIME := cortex-a53

TARGET_BOARD_PLATFORM := exynos7420
TARGET_BOOTLOADER_BOARD_NAME := m86
TARGET_NO_BOOTLOADER := true

# Kernel (prebuilt ACK 6.6.144-m86-a17 Image with CONFIG_M86_BUILTIN_DTB=y)
# Synced into prebuilt/Image by scripts/sync-twrp-to-gcp.sh; NEVER touch /dev/sda25 (dtb).
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64
BOARD_KERNEL_IMAGE_NAME := Image
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/Image

# S-Boot recovery.img contract (Android boot header v0, verified from live /dev/sda27)
BOARD_BOOTIMG_HEADER_VERSION := 0
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_BASE := 0x40000000
BOARD_KERNEL_OFFSET := 0x00080000
BOARD_RAMDISK_OFFSET := 0x02000000
BOARD_SECOND_OFFSET := 0x00f78000
BOARD_TAGS_OFFSET := 0x00000100
BOARD_MKBOOTIMG_ARGS := \
    --kernel_offset $(BOARD_KERNEL_OFFSET) \
    --ramdisk_offset $(BOARD_RAMDISK_OFFSET) \
    --second_offset $(BOARD_SECOND_OFFSET) \
    --tags_offset $(BOARD_TAGS_OFFSET)

# Kernel cmdline (merged with builtin exynos7420-m86.dts /chosen/bootargs by PRO5-INITRD-r3).
# Omit earlycon=exynos4210,0x14c30000 and console=ttySAC0,115200n8: physical UART2 is unwired
# and disabled in DTS (&serial_2 status="disabled"); ramoops@f9480000 keeps crash logs.
BOARD_KERNEL_CMDLINE := \
    console=tty0 \
    rdinit=/init \
    maxcpus=8 \
    loglevel=4 \
    nokaslr \
    panic=5 \
    oops=panic \
    drm.vblankoffdelay=100 \
    drm.dumb_render_allow=1 \
    androidboot.hardware=m86 \
    androidboot.boot_devices=soc@0/15570000.ufs \
    androidboot.selinux=permissive

# Ramdisk compression (LZMA keeps TWRP 12.1 ramdisk ~7-10 MiB within the 14.92 MiB budget;
# requires CONFIG_RD_LZMA=y and dynamic/LZMA initrd support in kernel m86-initrd.c)
BOARD_RAMDISK_USE_LZMA := true

# Physical GPT Partitions (UFS 15570000.ufs; NO dynamic partitions / NO super)
#   sda26 bootimg = 25,161,728 B (24 MiB - 4 KiB safety margin, aligned with device/meizu/m86)
BOARD_FLASH_BLOCK_SIZE := 262144
BOARD_BOOTIMAGE_PARTITION_SIZE := 25161728
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 33554432
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 8589934592
BOARD_CACHEIMAGE_PARTITION_SIZE := 536870912
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_COPY_OUT_VENDOR := vendor

# Platform metadata
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := 2099-12-31
PLATFORM_VERSION := 127
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)

# Recovery / TWRP Core
BOARD_HAS_LARGE_FILESYSTEM := true
RECOVERY_SDCARD_ON_DATA := true
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab
# Do not re-parse /vendor/etc/fstab.m86 over recovery.fstab: Android 17's vendor
# fstab maps sda43 (by-name/cache) to /metadata with formattable (which would
# inject a duplicate unwarned "Metadata" wipe entry alongside /cache) and would
# overwrite recovery.fstab's dual ext4/f2fs /data entry without twrp.flags.
TW_SKIP_ADDITIONAL_FSTAB := true

TW_THEME := portrait_hdpi
TW_EXTRA_LANGUAGES := true
TW_USE_TOOLBOX := true
TW_INCLUDE_REPACKTOOLS := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_LIBRESETPROP := true
TW_INCLUDE_NTFS_3G := true
TW_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID := true
# Keep recovery.img comfortably inside 32 MiB /dev/sda27 with the 19.45 MiB
# Android 17 kernel (ftrace/BPF enabled): drop nano/terminfo (12 MiB raw),
# bash (/sbin/sh mksh is present), and dynamic-partition lp* tools (GPT-only).
TW_EXCLUDE_NANO := true
TW_EXCLUDE_BASH := true
TW_EXCLUDE_LPDUMP := true
TW_EXCLUDE_LPTOOLS := true

# Display: Native DRM/KMS (DECON7 exynos-drm on /dev/dri/card0, DSI-1 1080x1920)
# Kernel has # CONFIG_DRM_FBDEV_EMULATION is not set; DRM backend is mandatory.
# RGBX_8888 pairs DRM_FORMAT_XBGR8888 ([R,G,B,X] LE) with GGL_PIXEL_FORMAT_RGBA_8888
# so DECON7 renders exact colors without R/B channel swap.
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TW_BRIGHTNESS_PATH := "/sys/class/backlight/m86-panel/brightness"
TW_MAX_BRIGHTNESS := 255
TW_DEFAULT_BRIGHTNESS := 160

# Battery & CPU Temperature (verified from live pro5-usb sysfs)
# Upstream bootable/recovery/Android.mk tests TW_USE_LEGACY_BATTERY_SERVICES
# before setting it from TW_CUSTOM_BATTERY_PATH, so set both explicitly.
TW_USE_LEGACY_BATTERY_SERVICES := true
TW_CUSTOM_BATTERY_PATH := "/sys/class/power_supply/m86-bq27532"
TW_CUSTOM_CPU_TEMP_PATH := "/sys/class/thermal/thermal_zone2/temp"

# Input & Haptics:
#   event0 = drv260x:haptics (EV_FF)
#   event1 = fpc1155-mback
#   event2 = Meizu PRO 5 ST FTS (1080x1920 multitouch)
#   event3 = Meizu-PRO5 Headset
#   event4 = gpio-keys (Power + VolUp/VolDown)
TW_INPUT_BLACKLIST := "hbtp_vm"

# USB: ADB + MTP + Sideload over ConfigFS FunctionFS (UDC = 15400000.usb)
# NOTE: bootable/recovery/Android.mk enables MTP iff TW_EXCLUDE_MTP is empty
# (ifeq ($(TW_EXCLUDE_MTP),)). Keep TW_EXCLUDE_MTP unset (do NOT set to false!).
# TW_EXCLUDE_MTP :=

# Encryption (v1: disabled; physical GPT without FBE decryption yet)
# NOTE: bootable/recovery/Android.mk tests emptiness (ifneq ($(VAR),)).
# Keep these unset/commented out (setting := false would pull in keystore2/FBE!).
# TW_INCLUDE_CRYPTO :=
# TW_INCLUDE_CRYPTO_FBE :=
# TW_INCLUDE_FBE_METADATA_DECRYPT :=

# Debug & Logging
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true
