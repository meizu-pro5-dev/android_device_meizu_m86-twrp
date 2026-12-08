#
# Copyright (C) 2026 Meizu PRO 5 Mainline Project
# SPDX-License-Identifier: Apache-2.0
#
# TWRP 12.1 product configuration for Meizu PRO 5 (m86 / Exynos 7420)
#

# Inherit 64-bit base product configs from minimal-manifest-twrp (twrp-12.1)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

# Inherit common TWRP configuration
$(call inherit-product, vendor/twrp/config/common.mk)

# Inherit Meizu PRO 5 (m86) TWRP device configuration
$(call inherit-product, device/meizu/m86/device.mk)

# Device identifiers
PRODUCT_DEVICE := m86
PRODUCT_NAME := twrp_m86
PRODUCT_BRAND := Meizu
PRODUCT_MODEL := PRO 5
PRODUCT_MANUFACTURER := Meizu

PRODUCT_GMS_CLIENTID_BASE := android-meizu
