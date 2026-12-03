#!/bin/bash
#
# Thin hook: image packaging lives in esp-linux-bsp.

set -eu

IMAGES_DIR="$1"
STORAGE_TYPE="${2:-nor}"

[ "$STORAGE_TYPE" = "nor" ] || {
    echo "✗ Error: ESP32-S31 only supports NOR image packaging"
    exit 1
}

set -a
# shellcheck disable=SC1090
source "${BR2_CONFIG:-${CONFIG_DIR:+$CONFIG_DIR/.config}}" >/dev/null 2>&1 || true
set +a

fdtoverlay="${HOST_DIR}/bin/fdtoverlay"
fdtget="${HOST_DIR}/bin/fdtget"

# True when the DTB has a /soc/flash@* node with linux,mtd-name = "rootfs".
# The kernel mounts root=mtd:rootfs by that name; the address depends on
# the flash layout.
has_rootfs_node() {
    local node
    for node in $("$fdtget" -l "$1" /soc 2>/dev/null | grep '^flash@'); do
        [ "$("$fdtget" "$1" "/soc/$node" linux,mtd-name 2>/dev/null)" = rootfs ] && return 0
    done
    return 1
}

apply_kernel_overlays() {
    # ESP_LINUX_DTBOS is the list of overlays Buildroot built for this
    # kernel (see external.mk).
    [ -n "${ESP_LINUX_DTBOS:-}" ] || return 0

    local dtb_name dtb merged_dtb overlay_name
    local overlays=()

    dtb_name="$(basename "${BR2_LINUX_KERNEL_INTREE_DTS_NAME%% *}").dtb"
    dtb="$IMAGES_DIR/$dtb_name"
    merged_dtb="${dtb}.merged"

    [ -f "$dtb" ] || {
        echo "✗ Error: kernel DTB not found: $dtb"
        exit 1
    }
    [ -x "$fdtoverlay" ] || {
        echo "✗ Error: fdtoverlay not found: $fdtoverlay"
        exit 1
    }

    for overlay_name in $ESP_LINUX_DTBOS; do
        [ -f "$IMAGES_DIR/$overlay_name" ] || {
            echo "✗ Error: kernel DT overlay not found: $IMAGES_DIR/$overlay_name"
            exit 1
        }
        overlays+=("$IMAGES_DIR/$overlay_name")
    done

    echo "Applying kernel DT overlays to $dtb_name"
    "$fdtoverlay" -i "$dtb" -o "$merged_dtb" "${overlays[@]}"

    if [ -x "$fdtget" ] && ! has_rootfs_node "$merged_dtb"; then
        echo "✗ Error: merged ESP32-S31 DTB does not define the rootfs MTD device"
        exit 1
    fi

    mv "$merged_dtb" "$dtb"
}

# Locate esp-linux-bsp. Resolution order:
#   1) ESP_BSP_DIR if set (manual override / CI).
#   2) host package install dir (when BR2_PACKAGE_HOST_ESP_LINUX_BSP fetched it).
#   3) sibling checkout next to the buildroot tree (dev convenience).
if [ -z "${ESP_BSP_DIR:-}" ]; then
    if [ -x "${HOST_DIR:-}/share/esp-linux-bsp/tools/buildroot_post_image.sh" ]; then
        ESP_BSP_DIR="${HOST_DIR}/share/esp-linux-bsp"
    else
        ESP_BSP_DIR="$(pwd)/../esp-linux-bsp"
    fi
fi
ORCH="$ESP_BSP_DIR/tools/buildroot_post_image.sh"
if [ ! -x "$ORCH" ]; then
    echo "✗ Error: esp-linux-bsp orchestrator not found: $ORCH (set ESP_BSP_DIR)"
    exit 1
fi

apply_kernel_overlays

exec "$ORCH" esp32s31 "$STORAGE_TYPE" "$IMAGES_DIR"
