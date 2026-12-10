# Konfigurasi kernel kustom (A2)

Letakkan di sini berkas konfigurasi kernel hasil `make linux-menuconfig` (disimpan dengan
`make linux-update-defconfig` setelah A1 menunjuk berkas konfigurasi kernel kustom di
`menuconfig`, bagian Kernel). Namanya bebas, misalnya `linux.defconfig`.

Catat fitur yang dimatikan dan alasannya di `../docs/UKURAN-KERNEL.md`.
Jangan matikan dukungan modul, namespace, cgroup, devtmpfs, virtio, dan konsol serial.
