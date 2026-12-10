#!/usr/bin/env bash
# Menjalankan sistem Buildroot hasil build di QEMU dengan satu perintah.
# Pemakaian:  ./run.sh            (keluar dari QEMU: tekan Ctrl+A lalu X)
# Variabel:   BR_DIR=/path/ke/buildroot ./run.sh
#
# Perintah ini mengikuti board/qemu/x86_64/readme.txt di folder Buildroot.
# Bandingkan dengan berkas itu pada versi Buildroot yang dipakai, karena bisa berbeda.
set -euo pipefail

BR_DIR="${BR_DIR:-$(cd "$(dirname "$0")/../buildroot" && pwd)}"
IMG="$BR_DIR/output/images"

for f in bzImage rootfs.ext2; do
	[ -f "$IMG/$f" ] || { echo "Berkas $IMG/$f tidak ada. Jalankan build dulu." >&2; exit 1; }
done

exec qemu-system-x86_64 \
	-M pc \
	-m 512 \
	-kernel "$IMG/bzImage" \
	-drive file="$IMG/rootfs.ext2",if=virtio,format=raw \
	-append "rootwait root=/dev/vda console=ttyS0" \
	-nographic \
	-net nic,model=virtio -net user
