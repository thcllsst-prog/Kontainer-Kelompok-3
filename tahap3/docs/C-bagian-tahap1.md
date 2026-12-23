# Bagian C – Analisis Tahap 1 (KontainerOS, Debian 12 + live-build)

Penulis bagian ini: Nurkayla Safitri (251011005), pengerjaan Tahap 1.
Data mentah pengukuran: [`../data/tahap1-kontaineros.txt`](../data/tahap1-kontaineros.txt)

## 1. Diagram alur boot (Tahap 1)

```mermaid
flowchart TD
    A[Power on / VM start] --> B[BIOS / UEFI]
    B --> C[Bootloader<br/>ISOLINUX/GRUB di ISO, GRUB di sistem terpasang]
    C --> D[Kernel Linux 6.1.0-55 + initramfs]
    D --> E{Mode}
    E -->|Live ISO| F[live-boot: mount squashfs + overlay RAM]
    E -->|Terpasang| G[Mount rootfs /dev/sda2]
    F --> H[systemd PID 1]
    G --> H
    H --> I[multi-user.target<br/>containerd, jaringan, dll]
    I --> J[graphical.target]
    J --> K[LightDM - layar login]
    K --> L[Sesi XFCE - desktop KontainerOS]
```

Diagram boot Tahap 2 (Buildroot, QEMU) dilengkapi oleh Tim A/B di berkas gabungan.

## 2. Data pengukuran Tahap 1

Diukur di VM KontainerOS terpasang (RAM VM 3896 MB), 23 Des 2026.

| Metrik | Tahap 1 (KontainerOS) | Tahap 2 (Buildroot) |
|---|---|---|
| Ukuran ISO/image | ISO 1,75 GB (SHA256 di README); terpasang memakai 4,6 GB di disk | _diisi Tim A_ |
| RAM saat idle | 677 MB terpakai dari 3896 MB (tersedia 3218 MB), diukur dengan `free -m` setelah semua aplikasi ditutup | _diisi Tim A_ |
| Waktu boot | 11,4 dtk (kernel 4,96 + userspace 6,44) menurut `systemd-analyze`; belum termasuk firmware dan bootloader. Stopwatch dari VM dinyalakan sampai desktop muncul: 43 dtk | _diisi Tim A_ |
| Jumlah paket | 774 paket (`dpkg -l`) | _diisi Tim A_ |
| Port terbuka | Tidak ada port yang mendengarkan di antarmuka luar. Hanya `127.0.0.1:42399` (containerd, lokal). Port UDP 40725 milik Firefox sebagai klien, bukan layanan | _diisi Tim A_ |
| Jumlah proses | 113 | _diisi Tim A_ |

Pengukuran awal (1459 MB) masih ada Firefox yang terbuka, sehingga diulang dengan semua aplikasi ditutup. Data mentah ada di `../data/tahap1-kontaineros.txt`.

## 4. Analisis keputusan desain (Tahap 1)

**Keputusan 1: memakai distro penuh (Debian + systemd) dan bukan sistem minimal.**
Konsep OS: manajemen proses. systemd sebagai PID 1 memulai dan mengawasi layanan secara paralel (waktu userspace hanya sekitar 6,4 dtk walau ada desktop lengkap) dan memakai cgroup untuk membatasi sumber daya, yang juga dipakai runtime kontainer.
Trade-off: ekosistem paket besar dan mudah dipasang (apt), tetapi ukuran dan jumlah proses lebih besar (774 paket, 113 proses, RAM idle sekitar 0,7 GB dengan desktop) dibanding sistem minimal.

**Keputusan 2: image live berbasis squashfs + overlay, lalu bisa dipasang ke disk.**
Konsep OS: sistem berkas. Root filesystem dikompresi read-only (squashfs) dan perubahan ditulis di lapisan overlay, sehingga satu ISO bisa dipakai untuk uji coba tanpa merusak disk.
Trade-off: ISO kecil dan aman untuk dicoba, tetapi perubahan sesi live hilang saat mati, dan akses berkas terkompresi memakai CPU/RAM tambahan.

**Keputusan 3 (opsional): containerd ikut terpasang dan berjalan sejak boot.**
Konsep OS: isolasi proses dan memori (namespace dan cgroup). Trade-off: siap dipakai untuk topik kontainer, tetapi satu daemon selalu berjalan, dan membuka satu port lokal (127.0.0.1).

## 5. Kapan Tahap 1 cocok dipakai, serta refleksi

**Cocok dipakai** untuk workstation/pengembangan kontainer yang butuh desktop, banyak paket, dan kemudahan `apt`. **Kurang cocok** untuk perangkat tertanam atau kebutuhan boot cepat dan footprint sangat kecil (itu wilayah pendekatan Tahap 2).

**Kendala yang dihadapi:**
- Build di dalam kontainer podman; opsi `--apt-recommends false` membuat sebagian paket tidak ikut terpasang.
- Unggah lewat web GitHub menghilangkan izin eksekusi dan sering melewatkan berkas berawalan titik, sehingga konfigurasi dipindah ke `usr/share/kontaineros/tampilan/` dan hook memberi izin saat build.
- Ikon dock tidak tampil di tema, diselesaikan dengan menyalin berkas `.desktop` aplikasi dan memakai jalur ikon absolut.

**Pembagian kerja:** Tahap 1 dikerjakan terutama oleh koordinator (Nurkayla); anggota lain memberi masukan dan menguji. Rinciannya ada di `tahap1/docs/KONTRIBUSI.md`.

## Catatan penggunaan AI

Penyusunan draf, skrip pengukuran, dan penataan dokumen ini dibantu Claude (Anthropic). Angka pengukuran diambil langsung dari VM oleh penulis.
