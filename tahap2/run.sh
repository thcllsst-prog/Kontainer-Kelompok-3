#!/bin/sh
# run.sh - satu perintah untuk menjalankan sistem Kelompok 3 di QEMU.
# Pemilik: A1
#
# Folder Buildroot dianggap ada di ~/buildroot.
# Kalau letaknya berbeda, jalankan dengan:
#   BUILDROOT_DIR=/jalur/ke/buildroot ./run.sh

BUILDROOT_DIR="${BUILDROOT_DIR:-$HOME/buildroot}"
SKRIP="$BUILDROOT_DIR/output/images/start-qemu.sh"

if [ ! -x "$SKRIP" ]; then
  echo "Tidak menemukan $SKRIP"
  echo "Pastikan build Buildroot sudah selesai (make) dan folder benar."
  exit 1
fi

exec "$SKRIP"
