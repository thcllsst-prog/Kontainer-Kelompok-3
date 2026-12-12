# Perbandingan ukuran kernel (A2)

Cara mengukur: `ls -l output/images/bzImage` (cek nama berkas di `output/images/`) setelah tiap build.

| Konfigurasi | Ukuran (byte) | Selisih terhadap bawaan | Boot berhasil? |
|---|---|---|---|
| Bawaan (`qemu_x86_64_defconfig`) | 6.644.736 | - | Ya |
| Kustom (setelah fitur dimatikan) | 5.972.992 | -671.744 byte (hemat 10,11%) | Ya |

## Fitur yang dimatikan

| Opsi kernel | Alasan dimatikan |
|---|---|
| `CONFIG_SOUND`, `CONFIG_SND` (Sound card support) | QEMU tidak memasang kartu suara |
| `CONFIG_HWMON` (Hardware Monitoring) | Mesin virtual tidak punya sensor suhu atau kipas |
| `CONFIG_VHOST_MENU` (VHOST drivers) | Untuk sisi host yang menjalankan VM, bukan sistem guest |
| `CONFIG_SURFACE_PLATFORMS` | Khusus laptop Microsoft Surface |
| `CONFIG_USB_SUPPORT` (USB) | QEMU tidak memasang perangkat USB |
| `CONFIG_HID_SUPPORT` (HID) | Untuk keyboard/mouse USB; keyboard QEMU tetap berfungsi |
| `CONFIG_ATA`, `CONFIG_ATA_PIIX` (Serial ATA) | Disk QEMU memakai virtio (`/dev/vda`), bukan SATA |
| `CONFIG_ETHERNET` (driver Ethernet fisik) | Jaringan QEMU memakai virtio-net; `eth0` tetap aktif |
| `CONFIG_NETWORK_FILESYSTEMS` | Rootfs di disk virtio, bukan NFS |
| `CONFIG_MISC_FILESYSTEMS` | Filesystem khusus tidak dipakai |

## Fitur yang sengaja dipertahankan

| Opsi kernel | Alasan dipertahankan |
|---|---|
| `CONFIG_MODULES`, `CONFIG_MODULE_UNLOAD` | Bagian B butuh `insmod` dan `rmmod` |
| `CONFIG_NAMESPACES`, `CONFIG_CGROUPS` | Dibutuhkan modul B3 dan paket container |
| `CONFIG_DEVTMPFS`, `CONFIG_DEVTMPFS_MOUNT` | Node `/dev` dibuat otomatis |
| `CONFIG_VIRTIO_PCI`, `CONFIG_VIRTIO_BLK`, `CONFIG_VIRTIO_NET` | Disk dan jaringan QEMU memakai virtio |
| `CONFIG_SERIAL_8250_CONSOLE` | Konsol serial QEMU |
| `CONFIG_EXT4_FS` | Rootfs `rootfs.ext2` dibaca lewat driver ext4 |
| `CONFIG_TMPFS`, `/proc`, `/sys` | Dibutuhkan sistem, namespace, dan cgroup |
| `CONFIG_DRM` | QEMU menampilkan login di jendela grafis |

Dukungan modul (`CONFIG_MODULES`), namespace dan cgroup (dibutuhkan runc dan Bagian B),
`devtmpfs`, driver virtio, konsol serial, dan filesystem rootfs.
