# R86S sibling product:
# - keep using upstream virtio_x86_64_tv / virtio_x86_64 board assets
# - override only the GRUB menu file path
# - keep the same native bridge configuration as the generic GRUB sibling

include device/virt/virtio_x86_64_tv/BoardConfig.mk

AB_OTA_UPDATER := true
TARGET_BOOT_MANAGER := grub
TARGET_GRUB_ARCH := x86_64-efi
TARGET_GRUB_2ND_ARCH := i386-pc

# Keep upstream common boot functions and diagnostic menu, replacing only the
# upstream x86_64 Intel submenu. R86S uses vdc for metadata, not GSI.
TARGET_GRUB_BOOT_CONFIGS := \
    $(VIRT_COMMON_PATH)/bootmgr/grub/grub-boot.cfg \
    device/maleicacid/virtio_x86_64_tv_grub/r86s_virtio_tv/bootmgr/grub/grub-virtio-common.cfg \
    device/maleicacid/virtio_x86_64_tv_grub/r86s_virtio_tv/bootmgr/grub/grub-boot.cfg

# Native bridge (libndk_translation): arm64 + arm32.
TARGET_NATIVE_BRIDGE_ARCH := arm64
TARGET_NATIVE_BRIDGE_ARCH_VARIANT := armv8-a
TARGET_NATIVE_BRIDGE_CPU_VARIANT := generic
TARGET_NATIVE_BRIDGE_ABI := arm64-v8a

TARGET_NATIVE_BRIDGE_2ND_ARCH := arm
TARGET_NATIVE_BRIDGE_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_NATIVE_BRIDGE_2ND_CPU_VARIANT := generic
TARGET_NATIVE_BRIDGE_2ND_ABI := armeabi-v7a armeabi

TARGET_2ND_CPU_ABI := x86
TARGET_2ND_ARCH := x86
TARGET_2ND_ARCH_VARIANT := x86_64

include vendor/google/proprietary/ndk_translation-prebuilt/board/native_bridge_arm_on_x86.mk

BUILD_BROKEN_DUP_RULES := true

PX4_DRV_VENDOR_MODULES_ARCHIVE := \
    device/maleicacid/virtio_x86_64_tv_grub/px4_drv/prebuilt/px4_drv_vendor_modules.zip

BOARD_VENDOR_KERNEL_MODULES_ARCHIVE := $(PX4_DRV_VENDOR_MODULES_ARCHIVE)

# R86S-only MEI-backed HDCP 2.x kernel support.
# Same product-owned TARGET_KERNEL_CONFIG fragment approach as earth_pt1.config.
# Effective only with source-built kernel/virt/virtio, not a prebuilt kernel.
TARGET_KERNEL_CONFIG += \
    ../../../../../../device/maleicacid/virtio_x86_64_tv_grub/r86s_virtio_tv/configs/kernel/hdcp.config

# Source-built R86S kernel modules must also be listed in vendor_dlkm's
# modules.load; simply declaring CONFIG_x=m would only build/package them.
# MEI dependencies precede the Intel graphics driver.
BOARD_VENDOR_KERNEL_MODULES_LOAD += \
    mei.ko \
    mei-me.ko \
    mei_hdcp.ko \
    i915.ko

BOARD_VENDOR_SEPOLICY_DIRS += \
    device/maleicacid/virtio_x86_64_tv_grub/r86s_virtio_tv/sepolicy/vendor

include vendor/maleicacid/tv/config/BoardConfigVendorSePolicy.mk

# Shared persistent metadata disk for both GRUB products.
BOARD_VENDOR_SEPOLICY_DIRS += \
    device/maleicacid/virtio_x86_64_tv_grub/sepolicy/vendor
