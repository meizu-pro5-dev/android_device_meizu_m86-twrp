#
# Copyright (C) 2026 Meizu PRO 5 Mainline Project
# SPDX-License-Identifier: Apache-2.0
#
# Meizu PRO 5 (m86 / Exynos 7420) TWRP 12.1 device configuration
#

LOCAL_PATH := device/meizu/m86

# Non-A/B device with dedicated physical recovery partition (/dev/sda27, 32 MiB)
AB_OTA_UPDATER := false

# Original shipping API level (Android 5.1 Lollipop)
PRODUCT_SHIPPING_API_LEVEL := 22

# Default recovery properties (loaded from /prop.default early in recovery)
# - sys.usb.mtp.device_type=3 selects FunctionFS MTP (/dev/usb-ffs/mtp),
#   required on mainline Linux 6.6 where legacy /dev/mtp_usb does not exist.
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.build.system_root_image=false \
    sys.usb.configfs=1 \
    sys.usb.controller=15400000.usb \
    sys.usb.mtp.device_type=3
