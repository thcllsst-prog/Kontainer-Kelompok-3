# A2: Konfigurasi Kernel Kustom

## Lingkungan

- Buildroot: 2026.11
- Defconfig awal: `qemu_x86_64_defconfig`
- Kernel: Linux 6.18.7 (x86_64)
- Berkas konfigurasi kernel: `tahap2/kernel/linux.config`

## Cara kerja

Fitur kernel dimatikan lewat `make linux-menuconfig`, satu kelompok fitur per putaran. Setiap putaran dijalankan dengan urutan berikut:

1. Matikan fitur di `make linux-menuconfig`, lalu simpan.
2. `make linux-update-defconfig` untuk menyimpan konfigurasi.
3. `make linux-rebuild && make` untuk membangun ulang kernel.
4. `stat -c %s output/images/bzImage` untuk mengukur ukuran kernel.
5. Uji boot di QEMU: login sebagai `root`, lalu jalankan `uname -a` (dan `ip a` untuk putaran jaringan).

## Perbandingan ukuran kernel

| Kernel | Ukuran (byte) | Ukuran (KiB) |
|---|---|---|
| Bawaan | 6.644.736 | 6.489 |
| Kustom | 5.972.992 | 5.833 |
| **Penghematan** | **671.744** | **656 (10,11%)** |

Persen penghematan = (6.644.736 − 5.972.992) ÷ 6.644.736 × 100% = **10,11%**

## Rincian per putaran

| Putaran | Fitur dimatikan | Ukuran (byte) | Hemat (byte) | Hemat (% dari bawaan) | Boot |
|---|---|---|---|---|---|
| 0 | – (bawaan) | 6.644.736 | – | – | ya |
| 1 | Sound card support | 6.407.168 | 237.568 | 3,58% | ya |
| 2 | Hardware Monitoring, VHOST drivers, Microsoft Surface platform drivers | 6.394.880 | 12.288 | 0,18% | ya |
| 3 | USB support, HID bus support | 6.099.968 | 294.912 | 4,44% | ya |
| 4 | Serial ATA and Parallel ATA drivers (libata) | 5.989.376 | 110.592 | 1,66% | ya |
| 5 | Ethernet driver support, Wireless LAN | 5.972.992 | 16.384 | 0,25% | ya |
| 6 | Network File Systems, Miscellaneous filesystems | 5.972.992 | 0 | 0,00% | ya |
| **Total** | | | **671.744** | **10,11%** | |

## Fitur yang dimatikan dan alasannya

| Fitur | Opsi kernel | Alasan |
|---|---|---|
| Sound card support | `CONFIG_SOUND`, `CONFIG_SND`, `CONFIG_SND_HDA_INTEL`, `CONFIG_SND_HDA_GENERIC` | Perintah QEMU tidak memasang kartu suara. |
| Hardware Monitoring | `CONFIG_HWMON` | Mesin virtual tidak punya sensor suhu, tegangan, atau kipas. |
| VHOST drivers | `CONFIG_VHOST_MENU` | VHOST dipakai di sisi host yang menjalankan VM, bukan di sistem guest. |
| Microsoft Surface platform drivers | `CONFIG_SURFACE_PLATFORMS` | Khusus perangkat keras laptop Microsoft Surface. |
| USB support | `CONFIG_USB_SUPPORT` (termasuk `USB_XHCI_HCD`, `USB_EHCI_HCD`, `USB_UHCI_HCD`, `USB_STORAGE`) | Perintah QEMU tidak memasang perangkat USB. |
| HID bus support | `CONFIG_HID_SUPPORT` | HID dipakai untuk keyboard/mouse USB; keyboard QEMU memakai jalur lain dan tetap berfungsi setelah diuji. |
| Serial ATA (libata) | `CONFIG_ATA`, `CONFIG_ATA_PIIX` | Disk QEMU memakai virtio (`if=virtio`, `root=/dev/vda`), bukan SATA. |
| Ethernet driver support | `CONFIG_ETHERNET` (termasuk `NE2K_PCI`, `8139CP`) | Jaringan QEMU memakai `model=virtio`; driver kartu jaringan fisik tidak dipakai. |
| Network File Systems | `CONFIG_NETWORK_FILESYSTEMS` | Rootfs berada di disk virtio, bukan NFS. Isi menu sudah nonaktif, sehingga ukuran tidak berubah. |
| Miscellaneous filesystems | `CONFIG_MISC_FILESYSTEMS` | Filesystem khusus (misalnya squashfs, cramfs) tidak dipakai. Isi menu sudah nonaktif, sehingga ukuran tidak berubah. |

## Fitur yang sudah nonaktif di konfigurasi bawaan

Saat diperiksa, fitur berikut ternyata sudah mati sejak awal di konfigurasi bawaan Buildroot: Wireless (protokol), Bluetooth, NFC, CAN bus, Wireless LAN, XFS, Btrfs, JFS, F2FS, dan FUSE.

## Fitur yang sengaja dipertahankan

| Fitur | Opsi kernel | Alasan |
|---|---|---|
| Dukungan modul | `CONFIG_MODULES`, `CONFIG_MODULE_UNLOAD` | Dibutuhkan Bagian B untuk `insmod` dan `rmmod`. |
| Namespace dan cgroup | `CONFIG_NAMESPACES` (default), `CONFIG_CGROUPS` | Dibutuhkan modul B3 dan paket container. |
| devtmpfs | `CONFIG_DEVTMPFS`, `CONFIG_DEVTMPFS_MOUNT` | Membuat node `/dev` secara otomatis. |
| Virtio | `CONFIG_VIRTIO_PCI`, `CONFIG_VIRTIO_BLK`, `CONFIG_VIRTIO_NET` | Disk dan jaringan QEMU memakai virtio. |
| Konsol serial | `CONFIG_SERIAL_8250`, `CONFIG_SERIAL_8250_CONSOLE` | Konsol QEMU (`console=ttyS0`, `-serial stdio`). |
| ext4 | `CONFIG_EXT4_FS` | Rootfs `rootfs.ext2` dibaca lewat driver ext4. |
| tmpfs dan pseudo filesystem | `CONFIG_TMPFS`, `/proc`, `/sys` | Dibutuhkan sistem, namespace, dan cgroup. |
| Grafis | `CONFIG_DRM`, `CONFIG_DRM_BOCHS`, `CONFIG_DRM_QXL`, `CONFIG_DRM_VIRTIO_GPU` | QEMU menampilkan login di jendela grafis (`console=tty1`). |
| Networking options | `CONFIG_NET`, IPv4/IPv6 | Dibutuhkan jaringan dan paket container. |

Catatan: Overlay filesystem (`CONFIG_OVERLAY_FS`) nonaktif sejak konfigurasi bawaan. Jika Bagian B atau paket container membutuhkannya, opsi ini harus dinyalakan.

## Verifikasi

- Setelah setiap putaran, sistem boot di QEMU dan login `root` berhasil.
- `uname -a` setelah putaran terakhir: `Linux buildroot 6.18.7 #6 SMP PREEMPT_DYNAMIC ... x86_64 GNU/Linux`
- `ip a` setelah putaran 5: `eth0` aktif dengan alamat `10.0.2.15/24`, artinya jaringan virtio tetap berfungsi.
- Screenshot bukti disimpan oleh tim Dokumentasi di `tahap2/docs/`.

Perintah QEMU yang dipakai untuk uji boot (dari `board/qemu/x86_64/readme.txt`):

```
qemu-system-x86_64 -M pc -kernel output/images/bzImage -drive file=output/images/rootfs.ext2,if=virtio,format=raw -append "rootwait root=/dev/vda console=tty1 console=ttyS0" -serial stdio -net nic,model=virtio -net user
```

## Perubahan konfigurasi (git diff)

Hasil `git --no-pager diff board/qemu/x86_64/linux.config` terhadap konfigurasi bawaan Buildroot 2026.11:

```diff
 CONFIG_SYSVIPC=y
 CONFIG_CGROUPS=y
-CONFIG_MODULES=y
-CONFIG_MODULE_UNLOAD=y
 CONFIG_SMP=y
 CONFIG_HYPERVISOR_GUEST=y
 CONFIG_PARAVIRT=y
+# CONFIG_GCC_PLUGINS is not set
+CONFIG_MODULES=y
+CONFIG_MODULE_UNLOAD=y
 CONFIG_NET=y
 CONFIG_PACKET=y
 CONFIG_UNIX=y
@@ -14,40 +15,37 @@ CONFIG_PCI=y
 CONFIG_DEVTMPFS=y
 CONFIG_DEVTMPFS_MOUNT=y
 CONFIG_VIRTIO_BLK=y
+CONFIG_SCSI=y
 CONFIG_BLK_DEV_SD=y
 CONFIG_SCSI_VIRTIO=y
-CONFIG_ATA=y
-CONFIG_ATA_PIIX=y
 CONFIG_NETDEVICES=y
 CONFIG_VIRTIO_NET=y
-CONFIG_NE2K_PCI=y
-CONFIG_8139CP=y
+# CONFIG_ETHERNET is not set
 # CONFIG_WLAN is not set
+CONFIG_INPUT_FF_MEMLESS=y
 CONFIG_INPUT_EVDEV=y
 CONFIG_SERIAL_8250=y
 CONFIG_SERIAL_8250_CONSOLE=y
 CONFIG_VIRTIO_CONSOLE=y
 CONFIG_HW_RANDOM_VIRTIO=m
+CONFIG_PTP_1588_CLOCK=y
+# CONFIG_HWMON is not set
 CONFIG_DRM=y
 CONFIG_DRM_QXL=y
-CONFIG_DRM_BOCHS=y
 CONFIG_DRM_VIRTIO_GPU=y
-CONFIG_SOUND=y
-CONFIG_SND=y
-CONFIG_SND_HDA_INTEL=y
-CONFIG_SND_HDA_GENERIC=y
-CONFIG_USB=y
-CONFIG_USB_XHCI_HCD=y
-CONFIG_USB_EHCI_HCD=y
-CONFIG_USB_UHCI_HCD=y
-CONFIG_USB_STORAGE=y
+CONFIG_DRM_BOCHS=y
+# CONFIG_HID_SUPPORT is not set
+# CONFIG_USB_SUPPORT is not set
 CONFIG_VIRTIO_PCI=y
 CONFIG_VIRTIO_BALLOON=y
 CONFIG_VIRTIO_INPUT=y
 CONFIG_VIRTIO_MMIO=y
 CONFIG_VIRTIO_MMIO_CMDLINE_DEVICES=y
+# CONFIG_VHOST_MENU is not set
+# CONFIG_SURFACE_PLATFORMS is not set
 CONFIG_EXT4_FS=y
-CONFIG_AUTOFS4_FS=y
 CONFIG_TMPFS=y
 CONFIG_TMPFS_POSIX_ACL=y
+# CONFIG_MISC_FILESYSTEMS is not set
+# CONFIG_NETWORK_FILESYSTEMS is not set
 CONFIG_UNWINDER_FRAME_POINTER=y
```

Penjelasan baris yang berubah dengan sendirinya:

- `CONFIG_MODULES`, `CONFIG_MODULE_UNLOAD`, dan `CONFIG_DRM_BOCHS` hanya pindah urutan karena `make linux-update-defconfig` menyusun ulang berkas.
- `CONFIG_SCSI`, `CONFIG_INPUT_FF_MEMLESS`, dan `CONFIG_PTP_1588_CLOCK` sebelumnya ikut menyala karena dipilih oleh fitur yang dimatikan (SATA, HID, Ethernet). Sekarang opsi-opsi ini ditulis secara eksplisit, sehingga statusnya tidak berubah.
- `# CONFIG_GCC_PLUGINS is not set` ditambahkan otomatis oleh alat build dan hanya memengaruhi proses kompilasi.
- `CONFIG_AUTOFS4_FS` dihapus otomatis karena kemungkinan besar nama opsinya sudah tidak ada di kernel 6.18. Kernel automounter memang sudah nonaktif sejak awal.

## Cara memakai konfigurasi ini

Di menu `make menuconfig` Buildroot, buka **Kernel → Configuration file path** dan isi dengan path berkas `tahap2/kernel/linux.config` di repo. Lalu simpan defconfig kelompok dengan `make savedefconfig` (dilakukan oleh A1).
