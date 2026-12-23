# Log Kontribusi Tahap 2 - Kelompok 3

> Tiap anggota mengisi barisnya sendiri dari akun GitHub masing-masing, sama dengan riwayat commit
> (`git log --author="nama"`). Jangan menulis kontribusi atas nama orang lain.

| Nama | NIM | Akun GitHub | Tim | Tugas yang dikerjakan | Bukti (commit / berkas) |
|---|---|---|---|---|---|
| Siti Fauziah Amalia | 251011031 | stfauziahamalia | A1 Builder | Menyiapkan lingkungan (VirtualBox, Ubuntu, alat build); mengambil Buildroot dan memilih versi 2026.11; menjalankan build pertama dari defconfig QEMU (sempat terhenti karena disk penuh, lalu dilanjutkan); membuktikan sistem bisa boot di QEMU (login root); menyimpan defconfig kelompok ke tahap2/defconfig; menulis dan menguji run.sh, lalu menguji dari clone repo yang bersih; menulis .gitignore; mencatat perintah yang dipakai | tahap2/defconfig, .gitignore, build.log, screenshot boot QEMU, commit `git log --author="streak"` |
| Nirga Hayu Saputri | 251011047 | Nirganaaaaa | A1 Builder | Menyiapkan lingkungan, menjalankan build pertama dari defconfig QEMU, menyimpan defconfig, mengetes run.sh, mencatat perintah yang di pakai | defconfig, run.sh, docs/CATATAN-A1.md |
| Nia Ramadhani | 251011046 | NiaRamadhaniWajoo | A2 Kernel | Menganalisis konfigurasi kernel bawaan QEMU x86_64 (Linux 6.18.7); mematikan fitur yang tidak dipakai di QEMU dalam 6 putaran (sound, hwmon, VHOST, Surface, USB, HID, SATA, Ethernet, filesystem jaringan dan khusus) dengan uji boot tiap putaran; ukuran kernel turun dari 6.644.736 menjadi 5.972.992 byte (hemat 10,11%); memastikan modul, cgroup, devtmpfs, virtio, dan ext4 tetap aktif untuk Bagian B; mencatat fitur dan alasannya. Perintah build dijalankan di VM A1 | tahap2/kernel/linux.config, tahap2/kernel/catatan.md, commit `git log --author=streak` | 
| Nirga Hayu Saputri | 251011047 | Nirganaaaaa | A1 Builder | Menerapkan bahan A3 dan A4, build ulang (C++ dan libcgroup aktif), memperbaiki path overlay, menguji runc, ip, dan cgroup v2 di QEMU, menyimpan defconfig terbaru | tahap2/defconfig, docs/CATATAN-A1.md | 
| Siti Fauziah Amalia | 251011031 | stfauziahamalia | A1 Builder | menjalankan perintah build dan uji boot untuk A2 (6 putaran: make linux-menuconfig, make linux-rebuild, ukur bzImage, uji QEMU); mengarahkan defconfig ke tahap2/kernel/linux.config dan memverifikasi hasil build 5.972.992 byte | commit A1: arahkan konfigurasi kernel ke tahap2/kernel/linux.config, tahap2/defconfig (versi baru), screenshot stat dan uname -a di tahap2/docs/ |
| Nadilla Rahma Idris | 251011019 | ndilla019 | A4 Kustomisasi | Membuat folder `overlay/` berisi skrip boot `S99kontaineros` yang mencatat info boot (waktu, hostname, kernel, pengguna) ke `/var/log/kontaineros-boot.log`; membuat `users-table` untuk pengguna non-root `dev` (format `makeusers`); menyiapkan opsi hostname `kelompok3`, banner login, `BR2_ROOTFS_OVERLAY`, dan `BR2_ROOTFS_USERS_TABLES`; menguji hasil build di QEMU (banner muncul, skrip boot jalan, `dev` bukan root dan ditolak saat membaca `/etc/shadow`); memperbaiki skrip boot yang sempat `Permission denied` dengan memberi izin eksekusi lalu build ulang | `tahap2/overlay/`, `tahap2/users-table`, screenshot boot QEMU, screenshot `whoami`/`id` dan `/etc/shadow`, commit `git log --author="streak"`|
| Nur Fadillah | 251011115 | nurfadillah9229-rgb | A3 Rootfs dan paket | Memastikan sistem init (BusyBox init); memilih paket sesuai use case container: runc, iproute2, libcgroup (beserta libcgroup tools); mencatat nama opsi Buildroot, fungsi, alasan, dan dependensi tiap paket; menyerahkan daftar paket ke A1 untuk diterapkan; menyusun catatan A3 dan hasil verifikasi (runc --version, ip a, cgget -h) yang diuji bersama Nirga di VirtualBox-nya | tahap2/docs/A3-rootfs-dan-paket.md, screenshot verifikasi, commit git log --author="streak" |
| Suhartini | 251011044 | Tittie01 | B2 uji Modul | Menjalankan uji modul di QEMU, mencatat hasil cat /dev/nsinfo dan dmesg, serta membuat dokumentasi dan upload screenshot |  tahap2/docs/B-modul-kernel.md dan screenshot di folder tahap2/docs/ |
| Bintang | 251011130 | bintanggg277 | B1 Kode Modul | Melengkapi modul /dev/nsinfo (info namespace dan cgroup), kompilasi dan uji di QEMU (build sementara A1+A2) | tahap2/module/kontaineros_nsinfo.c, commit `git log --author=bintanggg277` |
| Suhartini | 251011044 | Tittie01 | B2 Uji Modul | Uji modul kontaineros_nsinfo.ko di QEMU dengan rootfs-uji.ext2 (mount & injeksi .ko ke /lib/modules/), verifikasi cat /dev/nsinfo sebelum unshare (PID 37, hostname (none)) dan sesudah unshare -u -p -n -m -f sh + hostname kontainer (PID 42, PID ns 4), serta melengkapi dokumentasi | tahap2/docs/B-modul-kernel.md, tahap2/docs/nsinfo-qemu.jpeg |
| Siti Fauziah Amalia | 251011031 | stfauziahamalia | A1 Builder | Menyiapkan lingkungan (VirtualBox, Ubuntu, alat build); mengambil Buildroot 2026.11; menjalankan build pertama dari defconfig QEMU dan membuktikan boot di QEMU; menyimpan defconfig kelompok dan menulis .gitignore; menguji run.sh dari clone repo yang bersih; membangun image gabungan A1 sampai A4 di VM A1 (memperbaiki path overlay lewat menuconfig); menjalankan build bagian A2 (konfigurasi kernel) di VM A1; mengompilasi modul kernel Tim B terhadap kernel hasil build (vermagic 6.18.7); mengaktifkan unshare di BusyBox dan membangun ulang; memperbaiki izin skrip boot S99kontaineros secara lokal dan membangun ulang; menjalankan boot ulang dengan noapic saat terjadi kernel panic; membagikan hasil build ke Tim B lewat Google Drive | tahap2/defconfig, .gitignore, tahap2/docs/CATATAN-A1.md, riwayat commit (git log --author="AKUN"), build.log, screenshot boot QEMU |
| Nirga Hayu Saputri | 251011047 | AKUN_GITHUB | A1 Builder | Menyiapkan lingkungan build; menjalankan build pertama dan build gabungan A1 sampai A4; menjalankan build bagian A2 di VM A1; mengompilasi modul Tim B terhadap kernel hasil build; membagikan hasil build lewat Google Drive | tahap2/docs/, riwayat commit (git log --author="AKUN_GITHUB") |
## Catatan kendala dan pembelajaran

# A1: Kendala dan pembelajaran

### Kendala
- Build sempat terhenti di tengah jalan, lalu dilanjutkan dengan make -j2 2>&1 | tee -a build.log
- git clone sempat gagal karena memiliki link repo yang salah dan passsword akun, bukan token. Di perbaiki dengan link repo asli dan Personal Acces Token
- git commit sempat bilang "nothing to commit" karena defconfig dan run.sh sudah ada di repo
- Build ulang setelah menambah paket A3. libcgroup butuh C++ support di toolchain, jadi toolchain dibangun ulang
- Build gagal di target-finalize karena path overlay di fragment salah. Diperbaiki dengan path penuh ke repo
- Verifikasi di QEMU: runc --version, ip a, dan cgroup v2 harus di-mount manual (mount -t cgroup2 none /sys/fs/cgroup)

### Pembelajaran
1. Opsi kernel bernilai `y` (masuk ke `bzImage`), `m` (modul), atau tidak dibangun; mengecilkan kernel berarti mematikan opsi yang tidak dipakai.
2. Matikan satu kelompok fitur per putaran dan uji boot tiap kali, agar penyebab masalah langsung ketahuan.
3. Nomor build di `uname -a` (`#4`, `#5`, `#6`) naik setiap kernel dikompilasi ulang; nomor sama berarti tidak ada kode yang berubah.
4. Keputusan didasarkan pada perintah QEMU di `readme.txt`: disk dan jaringan memakai virtio, jadi SATA dan Ethernet fisik aman dimatikan.
5. Konfigurasi bawaan Buildroot sudah ramping, sehingga penghematan 10,11% sudah mendekati batas aman.

# A2: Kendala dan Pembelajaran

## Kendala

| Kendala | Cara mengatasi |
|---|---|
| Build dijalankan di VM A1, bukan di mesin A2. | Pekerjaan dipecah per putaran; hasil (angka byte dan screenshot) dikirim balik untuk dicatat. |
| Screenshot menuconfig pertama tidak terbaca. | Dikirim ulang sebagai lampiran gambar biasa. |
| Putaran 6: ukuran tetap 5.972.992 byte dan `uname -a` tetap `#6`, dikira perubahan tidak tersimpan. | Dicek dengan `grep` pada `.config`: opsi sudah `is not set`. Penyebabnya, isi kedua menu sudah nonaktif sejak konfigurasi bawaan, jadi tidak ada kode yang berubah. |
| `git diff` menampilkan baris yang tidak diubah langsung (`MODULES` pindah posisi, muncul `SCSI`, `PTP_1588_CLOCK`). | `make linux-update-defconfig` menyusun ulang urutan dan menulis eksplisit opsi yang sebelumnya ikut menyala otomatis. Fitur penting dicek satu per satu dan masih ada. |
| `linux.config` tersimpan di dalam folder Buildroot, bukan di repo. | Disalin ke `tahap2/kernel/`; A1 mengarahkan **Configuration file path** ke berkas itu. Folder `buildroot` dan repo harus berdampingan. |

Masih perlu dikonfirmasi ke Tim B dan A3: overlayfs nonaktif sejak awal, dan opsi namespace (misalnya `USER_NS`) perlu dicek bila dibutuhkan.

## A3 Kendala dan Pembelajaran

### Kendala
- Menunggu giliran build. Pengerjaan A3 bergantung pada A1 yang menjalankan build. Pada saat yang sama A1 masih mengerjakan konfigurasi kernel dari A2, sehingga paket A3 baru bisa diterapkan dan diuji setelah itu.
- Menemukan informasi paket. Nama opsi, dependensi, dan fungsi tiap paket harus dicari di file Config.in pada folder package/ di repo Buildroot. Pada awalnya sulit memahami bagian depends on, select, dan help.
- Dependensi paket. runc membutuhkan Go dan toolchain dengan thread, iproute2 membutuhkan MMU dan header kernel minimal 3.4, sedangkan libcgroup membutuhkan toolchain dengan C++ dan thread. Opsi libcgroup tools juga harus diaktifkan terpisah, kalau tidak perintah cgroup tidak ada di sistem.
- Pengujian cgroup. Saat menjalankan cgget -h muncul pesan bahwa /proc/cgroups hanya menampilkan controller v1. Untuk melihat controller v2, cgroup2 perlu dipasang manual (mount -t cgroup2 none /sys/fs/cgroup), sehingga muncul controller cpu, memory, dan pids.
- Lingkungan pengujian. Pengujian dimulai di laptop saya lalu diselesaikan di laptop Nirga (nirga-VirtualBox), sehingga nama mesin pada screenshot berbeda dengan nama saya.
- Memasukkan bukti ke GitHub. Foto yang diseret langsung ke dalam tabel Markdown merusak tampilan tabel, sehingga bukti dibuat per bagian dengan judul, hasil, dan foto di bawahnya.

### Pembelajaran
- Memilih paket harus mengikuti use case. Untuk sistem container, saya memilih runc (menjalankan container), iproute2 (jaringan), dan libcgroup (mengelola cgroup), lengkap dengan alasan pemilihannya.
- Setiap paket Buildroot punya file Config.in yang berisi nama opsi (BR2_PACKAGE_...), dependensi, dan penjelasan fungsi, sehingga bisa dicek sebelum build.
- Pilihan paket memengaruhi bagian lain. runc dan libcgroup butuh dukungan namespace dan cgroup di kernel, jadi saya perlu berkoordinasi dengan A2 agar fitur itu tidak dimatikan saat kernel diperkecil. Paket seperti runc juga menambah waktu build karena membutuhkan Go.
- Mengaktifkan paket di menuconfig tidak otomatis membangunnya. Build baru berjalan setelah perintah make dijalankan, dan menggabungkan perubahan beberapa tim dalam satu kali build menghemat waktu.
- Hasil kerja harus dibuktikan. Verifikasi dengan runc --version, ip a, dan cgget -h menunjukkan paket benar-benar terpasang dan berjalan di sistem, bukan hanya tercatat di konfigurasi.
- Kerja tim membutuhkan komunikasi dan pencatatan yang jelas, termasuk siapa mengerjakan apa pada pengujian.
  
## A4: Kendala dan pembelajaran

- Skrip boot `S99kontaineros` sempat `Permission denied` saat sistem menyala dan mati karena belum punya izin eksekusi. Diperbaiki dengan `chmod +x`, lalu build ulang. Pembelajaran: isi `overlay/` disalin apa adanya ke rootfs, jadi izin file harus benar sebelum build.
- Perubahan di `overlay/` atau `users-table` tidak langsung terlihat di sistem. Harus build ulang (`make`) supaya disalin ke rootfs.
- Format `users-table` mengikuti aturan `makeusers` (nama, UID, grup, GID, password, home, shell, grup tambahan, keterangan). Password awal masih berupa teks bawaan, jadi perlu diganti sebelum dipakai.
- Sempat salah ketik perintah: nama folder `Kontainer-Kelompok-3` ditulis huruf kecil, titik pada `.config` hilang, dan dua perintah tergabung dalam satu baris. Pembelajaran: Linux membedakan huruf besar dan kecil, dan tombol Tab membantu mengisi nama otomatis.
- `run.sh` mencari folder `buildroot` di lokasi yang salah, sehingga gagal dijalankan. Sementara sistem dinyalakan lewat `start-qemu.sh`, lalu `run.sh` diperbaiki.
- Upload lewat web GitHub tidak menyimpan izin eksekusi. Setelah clone repo, jalankan `chmod +x tahap2/overlay/etc/init.d/S99kontaineros` sebelum build.

## B2: Kendala dan Pembelajaran

### Kendala
- Saat pengujian awal pada image lama, muncul unshare: not found ketika menjalankan unshare -u -p -n -f sh karena applet unshare belum aktif di BusyBox[span_3](start_span)[span_3](end_span)[span_4](start_span)[span_4](end_span). Hal ini dilaporkan ke A1/tim, lalu A1 mengaktifkan CONFIG_UNSHARE dan menyediakan image baru (images-FINAL-v2-unshare.tar.gz) untuk pengujian ulang serta meminta A3/koordinator menambahkan CONFIG_UNSHARE=y ke konfigurasi/fragment di repo[span_5](start_span)[span_5](end_span).
- Arsip images-FINAL-v2-unshare.tar.gz tidak ada di ~/Downloads saat diekstrak.
- rootfs.ext2 bawaan belum memuat kontaineros_nsinfo.ko.
- Sempat ada typo perintah/opsi QEMU (seperti -netnic, dan mode=virtto).
- Link gambar sempat 404 karena beda ekstensi (.jpg vs .jpeg).
- rmmod kontaineros_nsinfo dan dmesg | tail belum sempat di-screenshot.

### Pembelajaran
- Memahami alur pengujian modul kernel di QEMU, pembacaan informasi namespace/cgroup, serta pentingnya sinkronisasi konfigurasi image antarbagian dalam tim[span_6](start_span)[span_6](end_span)[span_7](start_span)[span_7](end_span).

## Pembelajaran

1. Opsi kernel bernilai `y` (masuk ke `bzImage`), `m` (modul), atau tidak dibangun; mengecilkan kernel berarti mematikan opsi yang tidak dipakai.
2. Matikan satu kelompok fitur per putaran dan uji boot tiap kali, agar penyebab masalah langsung ketahuan.
3. Nomor build di `uname -a` (`#4`, `#5`, `#6`) naik setiap kernel dikompilasi ulang; nomor sama berarti tidak ada kode yang berubah.
4. Keputusan didasarkan pada perintah QEMU di `readme.txt`: disk dan jaringan memakai virtio, jadi SATA dan Ethernet fisik aman dimatikan.
5. Konfigurasi bawaan Buildroot sudah ramping, sehingga penghematan 10,11% sudah mendekati batas aman.
6. Pakai salinan rootfs-uji.ext2 yang di-mount loop untuk menyisipkan .ko ke /lib/modules/ sebelum boot QEMU.
7. Jalankan mount -t proc proc /proc di shell QEMU sebelum membaca /dev/nsinfo.
8. Isolasi namespace terverifikasi dari PID global 37 ((none)) ke PID global 42 / PID ns 4 (kontainer) setelah unshare -u -p -n -m -f sh.
9. Samakan persis nama & ekstensi file upload (nsinfo-qemu.jpeg) dengan referensi di Markdown.

## Penggunaan alat bantu AI (wajib dideklarasikan)
- Dibantu Claude untuk menjelaskan langkah git (clone, config, commit, push), membaca peran error di terminal, dan merapikan catatan perintah. Menjalankan build Buildroot, menyimpan defconfig, dan menguji boot di QEMU dikerjakan sendiri.
- Claude (Anthropic) dipakai sebagai bantuan belajar dan penyusunan catatan. Semua perubahan dijalankan dan diuji sendiri di VM.
- Claude (Anthropic) dipakai untuk menjelaskan langkah kerja A1 dan A4 dengan bahasa yang lebih sederhana, membantu membaca pesan error dari tangkapan layar terminal, menyusun contoh isi skrip boot dan perintah pengujian, serta menyusun draf isian tabel kontribusi dan catatan kendala. Semua perintah dijalankan dan diuji sendiri di VirtualBox dan QEMU, dan hasilnya diverifikasi lewat tangkapan layar.
- Sebagian penyusunan draf dokumentasi dan langkah kerja dibantu oleh AI (Gemini), dan seluruh perintah, hasil pengujian, serta pengecekan dilakukan dan diverifikasi secara mandiri.
- Tim B: Claude (Anthropic) dipakai untuk menulis draf kode modul nsinfo dan perintah kompilasi serta uji. Kompilasi dan uji dijalankan sendiri.
