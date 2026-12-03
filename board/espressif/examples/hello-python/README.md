# hello-python

ESP32-S31 NOR flash image with CPython 3.12. At boot the example framework
runs `hello-python`, the script from the `hello-python` example in
[esp-linux-examples](https://github.com/espressif/esp-linux-examples):

```
Starting ESP Linux example: hello-python
Hello, ESP Linux! This is Python 3.12.15 on riscv32
~ #
```

## Configure and build

```sh
make -C <path-to-buildroot> \
  BR2_EXTERNAL=<path-to-esp-buildroot-external> \
  O=<path-to-output-directory> \
  espressif_esp32s31_function_core_board_nor_hello_python_defconfig
make -C <path-to-buildroot> O=<path-to-output-directory> -j"$(nproc)"
```

The prerequisites and the `esptool` setup are the same as for the board
defconfig; see the [top-level README](../../../../README.md).

## Deploy

The image has its own flash layout (`layout.cfg`). The root filesystem
starts right after the kernel at offset `0x900000` and gets 7 MiB, instead
of the default 4 MiB at `0xC00000`. Write the complete `s31_full_flash.bin`
at offset `0x0` as described in the top-level README. Do not write
`rootfs.cramfs` alone at the default offset.

## Files

| File | Purpose |
|---|---|
| `configs/..._nor_hello_python_defconfig` | The board's NOR defconfig plus Python and the files below |
| `layout.cfg` | The default layout with the rootfs slot at `0x900000` |
| `post-image.sh` | Packs the image with `layout.cfg` through the board post-image script |
| `dts/espressif/..._hello-python.dtso` | The matching rootfs window for the kernel, in place of the test-generic overlay |
| `rootfs_overlay/etc/esp-example.conf` | Runs `/usr/bin/hello-python` at boot |
| `package/esp-linux-hello-python/` | Installs the script from esp-linux-examples |
| `post-build.sh` | Trims the Python standard library so the image fits the slot |

## Root filesystem size

The trim is necessary: the byte-compiled standard library alone makes an
11 MiB cramfs. The script removes development tools, large optional
packages, rarely used codecs and the C extensions nothing uses afterwards,
and keeps what a typical script and a readable traceback need. The result
is a 6.6 MiB root filesystem including BusyBox and the C library.

Modules ship as `.pyc` only, which is Buildroot's default, because
compiling a large package on the board needs more RAM than it has.
`unicodedata` stays in so that hostname lookups work; `socket.getaddrinfo`
needs the `idna` codec. Adding `# BR2_PACKAGE_PYTHON3_UNICODEDATA is not set`
to the defconfig saves about 400 KiB.
