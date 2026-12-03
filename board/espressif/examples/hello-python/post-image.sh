#!/bin/sh
# SPDX-FileCopyrightText: 2026 Espressif Systems (Shanghai) CO LTD
# SPDX-License-Identifier: CC0-1.0

# Pack the hello-python image with its own flash layout.
set -eu
ESP_LAYOUT_CFG="$(cd "$(dirname "$0")" && pwd)/layout.cfg"
export ESP_LAYOUT_CFG
exec "$(dirname "$0")/../../esp32s31/post-image.sh" "$@"
