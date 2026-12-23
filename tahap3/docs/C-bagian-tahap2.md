# Bagian C – Analisis Tahap 2 (KontainerOS Mini, Buildroot + QEMU)

Penulis bagian ini: NAMA (NIM), pengerjaan Tahap 2 (A1 Builder).
Data mentah pengukuran: [`../data/tahap2-buildroot.txt`](../data/tahap2-buildroot.txt)

## 1. Diagram alur boot (Tahap 2)

Urutan di bawah disusun dari log boot QEMU (kernel 6.18.7, Buildroot 2026.11).

```mermaid
flowchart TD
    A["run.sh menjalankan qemu-system-x86_64"] --> B["BIOS virtual QEMU (SeaBIOS)"]
    B --> C["Kernel Linux 6.18.7 dimuat langsung lewat opsi -kernel<br/>tanpa bootloader terpisah"]
    C --> D["Inisialisasi memori, ACPI, PCI, timer, dan perangkat virtio"]
    D --> E["Mount rootfs ext2 dari /dev/vda (awalnya read-only)"]
    E --> F["/sbin/init (BusyBox init) menjadi PID 1<br/>rootfs di-remount read-write"]
    F --> G["rcS menjalankan skrip /etc/init.d/S*<br/>seedrng, syslogd, klogd, sysctl, jaringan (udhcpc), crond"]
    G --> H["S99kontaineros menulis catatan boot<br/>ke /var/log/kontaineros-boot.log"]
    H --> I["Banner /etc/issue dan prompt kontaineros login"]
```

Perbedaan utama dengan Tahap 1: kernel dimuat langsung oleh QEMU (tanpa ISOLINUX/GRUB), rootfs berupa satu berkas ext2 (tanpa squashfs dan overlay), dan PID 1 adalah BusyBox init yang menjalankan skrip secara berurutan, bukan systemd. Tidak ada lingkungan grafis, sistem berhenti di login teks.

## 2. Data pengukuran Tahap 2

Diukur di VM A1 (VirtualBox, Ubuntu). QEMU berjalan di dalam VirtualBox (nested), sehingga waktu boot lebih lambat dibanding mesin asli. RAM QEMU memakai nilai bawaan (sekitar 128 MB, opsi `-m` tidak diisi). RAM idle diukur setelah login dan sebelum modul kernel dimuat. Pengukuran dilakukan 23 Des 2026.

| Metrik | Tahap 1 (KontainerOS) | Tahap 2 (Buildroot) |
|---|---|---|
| Ukuran ISO/image | ISO 1,75 GB (SHA256 di README); terpasang memakai 4,6 GB di disk | `bzImage` 5.972.992 byte (sekitar 5,7 MiB) + `rootfs.ext2` 62.914.560 byte (60 MiB, ukuran partisi); terpakai 17,0 MB dari 55,1 MB di dalam sistem (`df -h /`) |
| RAM saat idle | 677 MB terpakai dari 3896 MB (tersedia 3218 MB), diukur dengan `free -m` setelah semua aplikasi ditutup | 9 MB terpakai dari 110 MB (tersedia 96 MB), diukur dengan `free -m` setelah login. RAM QEMU sekitar 128 MB (bawaan) |
| Waktu boot | 11,4 dtk (kernel 4,96 + userspace 6,44) menurut `systemd-analyze`; belum termasuk firmware dan bootloader. Stopwatch dari VM dinyalakan sampai desktop muncul: 43 dtk | 31 dtk (stopwatch dari QEMU dijalankan sampai muncul `kontaineros login:`); `/proc/uptime` saat login 30,64 dtk. QEMU berjalan di dalam VirtualBox (nested) |
| Jumlah paket | 774 paket (`dpkg -l`) | 39 paket (`make show-targets`, paket target yang dibangun Buildroot) |
| Port terbuka | Tidak ada port yang mendengarkan di antarmuka luar. Hanya `127.0.0.1:42399` (containerd, lokal). Port UDP 40725 milik Firefox sebagai klien, bukan layanan | Tidak ada port yang mendengarkan (`netstat -tuln` kosong: 0 TCP dan 0 UDP listening). Jaringan QEMU memakai `-net user` (NAT) |
| Jumlah proses | 113 | 43 (`ps \| wc -l` menghasilkan 44 baris, dikurangi 1 baris judul) |

**Catatan keterbatasan pengukuran:**

- RAM yang tersedia berbeda jauh (3896 MB pada Tahap 1, sekitar 128 MB pada Tahap 2), jadi angka RAM idle dibaca bersama konteksnya, bukan sebagai perbandingan mutlak.
- Waktu boot Tahap 1 sampai desktop, Tahap 2 hanya sampai login teks. Angka `systemd-analyze` tidak punya padanan di Tahap 2, sehingga perbandingan yang paling setara adalah stopwatch dengan stopwatch.
- Jumlah paket tidak setara persis: 774 dari `dpkg -l` menghitung semua paket Debian terpasang, sedangkan 39 dari Buildroot menghitung paket target yang dipilih untuk dibangun.
- Banner login masih berisi teks bawaan `ISI_TOKEN_KELOMPOK` saat pengukuran. Token unik kelompok belum dimasukkan, dan itu tidak memengaruhi angka di atas.

**Ringkasan perbandingan:** dengan angka di atas, Tahap 2 memakai sekitar 9 MB RAM dibanding 677 MB (sekitar 75 kali lebih kecil), 39 paket dibanding 774 (sekitar 20 kali lebih sedikit), dan 43 proses dibanding 113. Tahap 2 juga tidak membuka port apa pun, sedangkan Tahap 1 membuka satu port lokal untuk containerd.

## 3. Mekanisme modifikasi kernel

Modul `kontaineros_nsinfo` adalah modul kernel out-of-tree berupa *char device*. Modul dikompilasi di VM A1 terhadap kernel hasil build (`make BR=$HOME/buildroot`) dan menghasilkan `kontaineros_nsinfo.ko` dengan `vermagic: 6.18.7 SMP preempt mod_unload`. Versi itu sama dengan kernel yang berjalan di QEMU, dan itu syarat agar modul bisa dimuat.

```mermaid
flowchart TD
    A["insmod kontaineros_nsinfo.ko"] --> B["system call pemuat modul<br/>(init_module atau finit_module)"]
    B --> C["Kernel memeriksa vermagic dan memuat modul"]
    C --> D["Fungsi module_init berjalan:<br/>mendaftarkan char device, membuat class,<br/>membuat node /dev/nsinfo"]
    D --> E["cat /dev/nsinfo: open lalu read"]
    E --> F["VFS memanggil file_operations modul:<br/>fungsi nsinfo_read"]
    F --> G["nsinfo_read membaca namespace dan cgroup<br/>milik proses yang membaca"]
    G --> H["Teks dikembalikan ke ruang pengguna"]
    H --> I["rmmod: module_exit melepas device dan class"]
```

**Bukti pengujian di QEMU:**

- `insmod` menampilkan `kontaineros_nsinfo: loading out-of-tree module taints kernel.` dan `nsinfo: dimuat`. Pesan pertama muncul karena modul dikompilasi di luar pohon sumber kernel, sehingga kernel ditandai *tainted*.
- `lsmod` menampilkan `kontaineros_nsinfo` berukuran 12288 byte.
- `/dev/nsinfo` terbentuk dengan nomor mayor 250 (`crw-------`, milik root), cocok dengan `250 nsinfo` di `/proc/devices`.

**Perbandingan nomor namespace sebelum dan sesudah `unshare -u -p -n -f sh`:**

| Namespace | Di shell awal | Di dalam `unshare` |
|---|---|---|
| uts | 4026531838 | **4026532101** (berubah) |
| pid | 4026531836 | **4026532102** (berubah) |
| net | 4026531833 | **4026532103** (berubah) |
| ipc | 4026531839 | 4026531839 (sama) |
| user | 4026531837 | 4026531837 (sama) |
| cgroup | 4026531835 | 4026531835 (sama) |
| PID proses `cat` | 117 (global dan di namespace sama) | 2 di namespace (PID global 121) |

Hanya tiga namespace yang berganti, sesuai opsi `-u -p -n`. Ini menunjukkan bahwa `nsinfo_read` membaca informasi dari proses yang memanggil `read`, bukan nilai tetap. PID di dalam namespace baru bernilai kecil (2) walaupun PID global 121, karena namespace PID baru memulai penomoran sendiri.

**Dampak ke desain:** modul bergantung pada versi kernel (`vermagic`), sehingga kalau kernel dibangun ulang, modul harus dikompilasi ulang. Perintah `unshare` awalnya tidak ada di BusyBox, lalu diaktifkan lewat `CONFIG_UNSHARE=y` dan image dibangun ulang tanpa mengubah kernel.

## 4. Analisis keputusan desain (Tahap 2)

**Keputusan 1: memakai BusyBox init dan rootfs minimal, bukan systemd dan distro penuh.**
Konsep OS: manajemen proses. BusyBox init menjalankan skrip `/etc/init.d/S*` secara berurutan dan tidak punya pengawas layanan atau pengaturan sumber daya per layanan seperti systemd.
Trade-off: sistem sangat kecil (43 proses, 9 MB RAM idle, 39 paket) dan boot sampai login teks dalam sekitar 31 dtk walau berjalan di VM bersarang. Sebagai gantinya, tidak ada desktop, tidak ada `apt`, dan penambahan paket berarti membangun ulang image dari Buildroot.

**Keputusan 2: rootfs satu berkas ext2 di disk virtio, bukan squashfs + overlay.**
Konsep OS: sistem berkas. Rootfs di-mount dari `/dev/vda` sebagai ext2 (log kernel: `mounted filesystem ... ro without journal`), lalu di-remount read-write oleh init.
Trade-off: sederhana, perubahan tersimpan di berkas image, dan tidak memakai lapisan tambahan. Namun tanpa *journaling*, sistem berkas lebih rentan rusak bila QEMU dimatikan paksa, dan perubahan melekat pada berkas image (berbeda dengan mode live Tahap 1 yang membuang perubahan saat mati).

**Keputusan 3: fitur namespace dibaca lewat modul kernel *char device*, bukan program ruang pengguna.**
Konsep OS: I/O dan manajemen proses. Informasi namespace dibuka lewat antarmuka berkas `/dev/nsinfo` dengan `read`, mengikuti model "semua perangkat adalah berkas".
Trade-off: antarmukanya sederhana dan datanya diambil langsung dari kernel. Akibatnya, modul terikat pada versi kernel (`vermagic 6.18.7`), harus dikompilasi ulang bila kernel berubah, dan memuatnya membuat kernel berstatus *tainted* karena modul out-of-tree. Selain itu, berkas `.ko` harus dimasukkan ke rootfs lewat overlay agar ikut terbangun.

**Keputusan 4 (diisi A2): konfigurasi kernel kustom.**
[Isi dengan fitur kernel yang dimatikan, ukuran `bzImage` bawaan dibanding kustom, dan alasannya. Data ada di `tahap2/docs/UKURAN-KERNEL.md`.]

## 5. Kapan Tahap 2 cocok dipakai, serta refleksi

**Cocok dipakai** untuk perangkat tertanam, layanan kecil, atau lingkungan uji yang butuh footprint kecil, boot cepat, dan permukaan serangan minimal (tidak ada port terbuka). Hasil build juga bisa direproduksi dari satu `defconfig` dan satu skrip `run.sh`. **Kurang cocok** untuk workstation atau pengembangan yang butuh desktop dan kemudahan memasang paket, karena setiap perubahan paket menuntut build ulang (itu wilayah pendekatan Tahap 1).

**Kendala yang dihadapi:**

- Disk virtual VirtualBox terlalu kecil (20 sampai 25 GB) sehingga build berhenti dengan *No space left on device*. Solusinya membuat mesin baru dengan disk 60 GB.
- Build gabungan A1 sampai A4 gagal di tahap overlay karena `defconfig` berisi path absolut laptop anggota lain. Solusinya mengganti path overlay dan users table lewat `make menuconfig` dengan path VM A1.
- QEMU di dalam VirtualBox sesekali *kernel panic* saat boot (`IO-APIC + timer doesn't work`). Solusinya menambahkan opsi `noapic` pada `-append`. Panic ini tidak selalu muncul: boot pengukuran di atas berjalan normal tanpa `noapic`.
- Perintah `unshare` tidak ada di BusyBox saat Tim B menguji namespace. Solusinya mengaktifkan `CONFIG_UNSHARE=y` lewat berkas konfigurasi BusyBox di `menuconfig`, lalu membangun ulang.
- Unggahan lewat web GitHub menghilangkan izin eksekusi, sehingga skrip boot `S99kontaineros` ditolak (`Permission denied`) saat boot. Solusi sementara: `chmod +x` pada berkas di folder overlay lalu build ulang. Perbaikan permanen perlu diatur di Git oleh pemilik berkas.
- Berkas `.ko` belum ada di `tahap2/overlay/root/` pada repo, sehingga modul disalin manual ke rootfs untuk pengujian. Penempatan resmi diserahkan ke Tim B dan A4.
- Token unik kelompok di banner login belum diisi pada saat pengukuran (`ISI_TOKEN_KELOMPOK`).

**Pembagian kerja:** A1 (Builder) menyiapkan lingkungan, menjalankan build pertama dan build gabungan A1 sampai A4, menjalankan build bagian A2 di VM A1, mengompilasi modul Tim B terhadap kernel hasil build, membagikan hasil build lewat Google Drive, serta melakukan pengukuran Tahap 2. Rinciannya ada di `tahap2/docs/KONTRIBUSI.md`.

## Catatan penggunaan AI

Penyusunan draf, panduan langkah, dan penataan dokumen ini dibantu Claude (Anthropic). Angka pengukuran diambil langsung dari VM oleh penulis.
