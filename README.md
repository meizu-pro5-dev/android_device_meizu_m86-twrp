# Meizu PRO 5 (`m86` / Exynos 7420) — TWRP 12.1 Device Tree (Mainline Linux 6.6)

Meizu PRO 5（`m86` / Samsung Exynos 7420）的 **TWRP 12.1** 恢复模式设备树，基于主线化 **Linux 6.6.144 ACK** 内核构建，支持原生 DECON7 DRM/KMS 显示、ST FTS 触控、DRV2605 EV_FF 触觉反馈、双 `erofs`/`ext4` 分区兼容（同时支持 Android 17 EROFS 与官方 Flyme ext4 刷机）及 32 MiB `recovery` 分区硬预算。

---

## 特性概览 / Key Features

- **原生 DRM/KMS 显示**：通过 [`patches/0001-minuitwrp-drm-single-pipe-exynos-decon.patch`](patches/0001-minuitwrp-drm-single-pipe-exynos-decon.patch) 适配 `exynos-drm` 单管道 DECON7（1080×1920 `RGBX_8888`，无需 `DRM_FBDEV_EMULATION`）。
- **触觉反馈**：通过 [`patches/0002-minuitwrp-ev-ff-haptics.patch`](patches/0002-minuitwrp-ev-ff-haptics.patch) 驱动 `drv260x` `EV_FF` 线性马达。
- **双文件系统兼容与 Flyme 保护**：
  - `/system_root`（`sda41`）与 `/vendor`（`sda42/custom`）均支持 `erofs` / `ext4` 双挂。
  - 保留 Flyme 原生 `/cache` 兼容性，启用 `RECOVERY_SDCARD_ON_DATA := true` 以在格式化后自动重建 `/data/media`。
- **32 MiB 分区体积控制**：使用 LZMA ramdisk 压缩并裁剪非必要工具，确保打包后的 `recovery.img` 稳定小于 `33,554,432 B`（`32 MiB`）。
- **USB ADB / MTP**：通过 ConfigFS FunctionFS（UDC `15400000.usb`）提供 ADB、MTP 与 Sideload。

---

## 编译指南 / Build Instructions

### 1. 准备 TWRP 12.1 源码树

```bash
mkdir -p twrp-12.1 && cd twrp-12.1
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1
repo sync -c --no-clone-bundle --no-tags -j$(nproc)
```

### 2. 拉取设备树并放置预编译内核

```bash
git clone -b twrp-12.1 https://github.com/meizu-pro5-dev/android_device_meizu_m86-twrp.git device/meizu/m86

# 将基于 meizu-pro5-dev/linux (branch android17-m86) 编译的未压缩 Image 放入 prebuilt/Image
mkdir -p device/meizu/m86/prebuilt
cp /path/to/kernel/arch/arm64/boot/Image device/meizu/m86/prebuilt/Image
```

### 3. 应用 minuitwrp 补丁并编译

```bash
git -C bootable/recovery apply "$PWD/device/meizu/m86/patches/0001-minuitwrp-drm-single-pipe-exynos-decon.patch"
git -C bootable/recovery apply "$PWD/device/meizu/m86/patches/0002-minuitwrp-ev-ff-haptics.patch"

source build/envsetup.sh
export ALLOW_MISSING_DEPENDENCIES=true
lunch twrp_m86-eng
mka -j$(nproc) recoveryimage
```

生成的镜像位于 `out/target/product/m86/recovery.img`（须确认小于 `33,554,432 B`）。

---

## 刷入警告 / Flashing Notes

> 1. **严禁刷写 `/dev/sda25`（`dtb` 分区）**：内核已内嵌主线 DTB（`CONFIG_M86_BUILTIN_DTB=y`）。
> 2. **仅写入 `recovery` 分区（`/dev/sda27`）**：可通过 `fastboot flash recovery recovery.img` 或在现有 TWRP 中刷入镜像至 Recovery 分区。

---

## 许可证 / License

本项目源码遵循 [Apache License 2.0](LICENSE)。
