# Catatan A1 (Builder)

Buildroot versi 2026.11, target qemu_x86_64_defconfig.

## Perintah yang dipakai

1. sudo apt update
2. sudo apt install -y build-essential git wget cpio unzip rsync bc libncurses-dev file python3 qemu-system-x86
3. git clone https://gitlab.com/buildroot.org/buildroot.git
4. cd buildroot
5. git checkout 2026.11
6. make qemu_x86_64_defconfig
7. make -j2 2>&1 | tee build.log
8. make -j2 2>&1 | tee -a build.log (melanjutkan build yang terhenti)
9. output/images/start-qemu.sh (tes boot di QEMU, login root berhasil)
10. make savedefconfig BR2_DEFCONFIG=$HOME/defconfig
11. git clone https://github.com/thcllsst-prog/Kontainer-Kelompok-3
12. chmod +x run.sh lalu ./run.sh (tes run.sh)
13. cd ~/Kontainer-Kelompok-3 && git pull (mengambil bahan A2, A3, dan A4 dari repo)
14. make BR2_DEFCONFIG=../Kontainer-Kelompok-3/tahap2/defconfig defconfig (menerapkan defconfig kelompok yang memuat A2, A3, A4)
15. make menuconfig (mengganti path overlay dan users table milik laptop lain dengan path VM A1 di System configuration)
16. make -j2 2>&1 | tee -a build.log (build ulang gabungan A1 sampai A4)
17. ./output/images/start-qemu.sh (uji boot image gabungan: login root, hostname kontaineros, banner, runc --version, ip a)
18. make linux-menuconfig (mengatur konfigurasi kernel untuk bagian A2), lalu ls -l output/images/bzImage (mengukur ukuran kernel untuk tabel perbandingan A2)
19. cd ~/Kontainer-Kelompok-3/tahap2/module && make BR=$HOME/buildroot (mengompilasi modul kernel Tim B terhadap kernel hasil build)
20. modinfo kontaineros_nsinfo.ko | grep vermagic (memastikan versi kernel modul 6.18.7 cocok dengan image)
21. qemu-system-x86_64 ... -append "rootwait root=/dev/vda console=tty1 console=ttyS0 noapic" ... (menjalankan QEMU dengan noapic saat terjadi kernel panic di VirtualBox)
22. echo "CONFIG_UNSHARE=y" > ~/busybox-ns.fragment, lalu make menuconfig (mengisi Additional BusyBox configuration fragment files di Target packages, BusyBox, dengan path fragment), make busybox-reconfigure, make -j2 2>&1 | tee -a build.log (menambahkan perintah unshare di BusyBox)
23. unshare -u -p -n -f sh (uji namespace terpisah di image)
24. tar czf images-FINAL-A1-A4.tar.gz images (mengemas hasil build, diunggah ke Google Drive untuk Tim B)

## Kendala dan solusi

- Disk virtual VirtualBox terlalu kecil (20 sampai 25 GB) sehingga build berhenti dengan "No space left on device". Solusi: membuat mesin baru dengan disk 60 GB.
- git clone Buildroot gagal ("Authentication failed") karena alamat salah. Solusi: memakai https://gitlab.com/buildroot.org/buildroot.git.
- git describe menunjukkan 2026.11-325-g..., artinya belum di rilis resmi. Solusi: git checkout 2026.11.
- QEMU belum terpasang ("command not found"). Solusi: sudo apt install -y qemu-system-x86.
- git push ditolak ("Password authentication is not supported"). Solusi: memakai Personal Access Token sebagai password.
- Commit tidak tercatat atas akun GitHub karena email git otomatis. Solusi: git config --global user.email dengan email akun GitHub.
- Build gabungan gagal di tahap overlay karena defconfig berisi path laptop lain (/home/nirga/...). Solusi: mengganti path overlay dan users table lewat make menuconfig dengan path VM A1.
- QEMU di dalam VirtualBox sesekali kernel panic saat boot (IO-APIC + timer doesn't work). Solusi: menambahkan noapic pada -append.
- unshare tidak ada di BusyBox (unshare: not found) saat Tim B menguji namespace. Solusi: mengaktifkan CONFIG_UNSHARE lewat BusyBox config fragment di menuconfig, lalu membangun ulang.
- Perintah build untuk bagian A2 dijalankan di VM A1, karena hanya VM A1 yang punya lingkungan build.
