# Paket Buildroot yang dipilih (A3)

Sistem init: **ISI** (sesuai tabel kelompok; bawaan Buildroot QEMU adalah BusyBox init).

Syarat: minimal 3 paket sesuai use case. Isi tabel ini dengan paket yang benar-benar dipilih.

| Paket | Opsi Buildroot | Fungsi | Alasan relevan | Dependensi / catatan |
|---|---|---|---|---|
| runc | `BR2_PACKAGE_RUNC` | ISI | ISI | Butuh namespace dan cgroup di kernel; build lebih lama |
| iproute2 | `BR2_PACKAGE_IPROUTE2` | ISI | ISI | ISI |
| libcgroup (alat cgroup) | `BR2_PACKAGE_LIBCGROUP` | ISI | ISI | ISI |

## Verifikasi di sistem yang berjalan

| Paket | Perintah uji | Hasil |
|---|---|---|
| runc | `runc --version` | ISI |
| iproute2 | `ip a` | ISI |
| libcgroup | ISI | ISI |

## Dampak ukuran rootfs

ISI: ukuran `rootfs.ext2` sebelum dan sesudah menambah paket.
