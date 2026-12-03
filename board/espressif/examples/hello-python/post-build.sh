#!/bin/bash
# SPDX-FileCopyrightText: 2026 Espressif Systems (Shanghai) CO LTD
# SPDX-License-Identifier: CC0-1.0

# Post-build hook for the hello-python image: make CPython fit the 7 MiB
# rootfs slot. Removes the spare musl loaders and libstdc++ (Buildroot
# requires BR2_TOOLCHAIN_EXTERNAL_CXX for this toolchain, but nothing here
# is C++), then the parts of the Python standard library a small headless
# board does not need: development tools, big optional packages and rarely
# used codecs. Buildroot already leaves out curses, sqlite3, tk, IDLE,
# lib2to3, expat and the tests.
set -eu

TARGET_DIR="${1:?usage: post-build.sh TARGET_DIR}"
PYLIB=$(echo "$TARGET_DIR"/usr/lib/python3.*)

rm -f "$TARGET_DIR"/lib/ld-musl-riscv64.so.1 "$TARGET_DIR"/lib/ld-musl-riscv32-sp.so.1 \
      "$TARGET_DIR"/lib/libstdc++.so* "$TARGET_DIR"/usr/lib/libstdc++.so*

[ -d "$PYLIB" ] || exit 0

cd "${PYLIB:?}"
rm -rf __phello__ asyncio concurrent config-3.* ctypes dbm email/mime \
       ensurepip importlib/metadata importlib/resources multiprocessing \
       tomllib turtledemo unittest venv wsgiref xmlrpc zipfile zoneinfo

# Buildroot's pyc-only install leaves name.pyc where name.py was.
rm -f __hello__.pyc _aix_support.pyc _osx_support.pyc _pydatetime.pyc \
      _pydecimal.pyc _pyio.pyc aifc.pyc antigravity.pyc bdb.pyc bz2.pyc \
      cgi.pyc cgitb.pyc chunk.pyc cmd.pyc code.pyc codeop.pyc colorsys.pyc \
      configparser.pyc cProfile.pyc crypt.pyc csv.pyc decimal.pyc \
      difflib.pyc doctest.pyc fractions.pyc ftplib.pyc getpass.pyc \
      graphlib.pyc gzip.pyc imaplib.pyc imghdr.pyc lzma.pyc mailbox.pyc \
      mailcap.pyc modulefinder.pyc netrc.pyc nntplib.pyc nturl2path.pyc \
      optparse.pyc pdb.pyc pickle.pyc pickletools.pyc pipes.pyc \
      plistlib.pyc poplib.pyc profile.pyc pstats.pyc pyclbr.pyc pydoc.pyc \
      rlcompleter.pyc shelve.pyc smtplib.pyc sndhdr.pyc statistics.pyc \
      sunau.pyc symtable.pyc tabnanny.pyc tarfile.pyc telnetlib.pyc \
      this.pyc timeit.pyc trace.pyc tracemalloc.pyc turtle.pyc wave.pyc \
      webbrowser.pyc xdrlib.pyc zipapp.pyc

# Keep only the codecs a UTF-8 system and hostname lookup need.
find encodings -maxdepth 1 -name '*.pyc' \
    ! -name '__init__.pyc' ! -name 'aliases.pyc' \
    ! -name 'utf_8.pyc' ! -name 'utf_8_sig.pyc' ! -name 'utf_16*.pyc' \
    ! -name 'utf_32*.pyc' ! -name 'ascii.pyc' ! -name 'latin_1.pyc' \
    ! -name 'charmap.pyc' ! -name 'cp1252.pyc' ! -name 'cp437.pyc' \
    ! -name 'unicode_escape.pyc' ! -name 'raw_unicode_escape.pyc' \
    ! -name 'hex_codec.pyc' ! -name 'base64_codec.pyc' \
    ! -name 'undefined.pyc' ! -name 'idna.pyc' ! -name 'punycode.pyc' \
    -delete

# C extensions nothing uses after the trim above.
rm -f lib-dynload/_asyncio.* lib-dynload/_crypt.* lib-dynload/_ctypes.* \
      lib-dynload/_elementtree.* \
      lib-dynload/_lsprof.* lib-dynload/_multibytecodec.* \
      lib-dynload/_multiprocessing.* lib-dynload/_pickle.* \
      lib-dynload/_posixshmem.* lib-dynload/_queue.* lib-dynload/_statistics.* \
      lib-dynload/_xxinterpchannels.* lib-dynload/_xxsubinterpreters.* \
      lib-dynload/_zoneinfo.* lib-dynload/audioop.* lib-dynload/mmap.* \
      lib-dynload/resource.* lib-dynload/syslog.* lib-dynload/termios.* \
      lib-dynload/xxlimited.* lib-dynload/xxlimited_35.*

echo "hello-python post-build: $(du -sk . | cut -f1) kB of Python on the target"
