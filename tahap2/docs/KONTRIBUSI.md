# Log Kontribusi Tahap 2 - Kelompok 3

> Tiap anggota mengisi barisnya sendiri dari akun GitHub masing-masing, sama dengan riwayat commit
> (`git log --author="nama"`). Jangan menulis kontribusi atas nama orang lain.

| Nama | NIM | Akun GitHub | Tim | Tugas yang dikerjakan | Bukti (commit / berkas) |
|---|---|---|---|---|---|
| Siti Fauziah Amalia | 251011031 | ISI | A1 Builder | ISI | ISI |
| Nirga Hayu Saputri | 251011047 | Nirganaaaaa | A1 Builder | Menyiapkan lingkungan, menjalankan build pertama dari defconfig QEMU, menyimpan defconfig, mengetes run.sh, mencatat perintah yang di pakai | defconfig, run.sh, docs/CATATAN-A1.md |

## Catatan kendala dan pembelajaran
- Build sempat terhenti di tengah jalan, lalu dilanjutkan dengan make -j2 2>&1 | tee -a build.log
- git clone sempat gagal karena memiliki link repo yang salah dan passsword akun, bukan token. Di perbaiki dengan link repo asli dan Personal Acces Token
- git commit sempat bilang "nothing to commit" karena defconfig dan run.sh sudah ada di repo
  
## Penggunaan alat bantu AI (wajib dideklarasikan)
- Dibantu Claude untuk menjelaskan langkah git (clone, config, commit, push), membaca peran error di terminal, dan merapikan catatan perintah. Menjalankan build Buildroot, menyimpan defconfig, dan menguji boot di QEMU dikerjakan sendiri.


