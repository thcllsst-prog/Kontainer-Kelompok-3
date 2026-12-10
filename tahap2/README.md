# Tahap 2 - Sistem Buildroot (Kelompok 3, topik 5: distro pengembang container)

Sistem Linux mini yang dibangun dengan **Buildroot** (x86_64), dijalankan di **QEMU**.
Isi folder ini hanya bahan dan hasil kerja. Hasil build (`output/`, `dl/`) tidak disimpan di Git.

> Status: kerangka. Berkas bertanda **ISI** atau **TODO** harus dilengkapi tim masing-masing.
> Belum ada yang dibangun atau diuji dari kerangka ini.

## Isi folder

| Berkas / folder | Isi | Pemilik |
|---|---|---|
| `buildroot-options.fragment` | Opsi Buildroot yang ditambahkan ke defconfig QEMU (hostname, banner, overlay, pengguna, paket) | A1 (dengan bahan A3, A4) |
| `defconfig` | Hasil `make savedefconfig`. **Dibuat oleh A1**, belum ada di kerangka ini | A1 |
| `run.sh` | Satu perintah menjalankan sistem di QEMU | A1 |
| `overlay/` | Berkas yang disalin ke rootfs (banner, skrip boot) | A4 |
| `users-table` | Pengguna non-root (format `makeusers`) | A4 |
| `kernel/` | Konfigurasi kernel kustom dan catatan fitur yang dimatikan | A2 |
| `module/` | Modul kernel (char device) dan Makefile | Tim B |
| `docs/PAKET.md` | Paket yang dipilih beserta alasan | A3 |
| `docs/UKURAN-KERNEL.md` | Perbandingan ukuran kernel bawaan dan kustom | A2 |
| `docs/KONTRIBUSI.md` | Log kontribusi Tahap 2 | Dokumentasi |

## Cara membangun (A1)

Syarat: Linux sebagai pengguna biasa (bukan root), RAM 6 GB atau lebih, disk kosong 30 GB atau lebih.

```bash
sudo apt install -y build-essential git wget cpio unzip rsync bc libncurses-dev file python3 qemu-system-x86

# Letakkan buildroot dan tahap2 bersebelahan:  ~/proyek/buildroot  dan  ~/proyek/tahap2
git clone https://gitlab.com/buildroot.org/buildroot.git
cd buildroot
# git checkout <tag versi yang disepakati>

make qemu_x86_64_defconfig
cat ../tahap2/buildroot-options.fragment >> .config
make olddefconfig                      # menyelesaikan dependensi; cek apakah opsi masih ada
make menuconfig                        # bila perlu menyesuaikan (tekan / untuk mencari opsi)
make savedefconfig BR2_DEFCONFIG=$PWD/../tahap2/defconfig
make -j2 2>&1 | tee build.log          # lama; jangan dihentikan di tengah jalan
```

Setelah build:

```bash
cd ../tahap2
./run.sh                               # menjalankan sistem di QEMU
```

Opsi di `buildroot-options.fragment` memakai path `$(TOPDIR)/../tahap2/...`.
Kalau susunan foldernya berbeda, ubah path-nya.

## Urutan kerja

1. A1: build pertama dengan defconfig bawaan, buktikan bisa boot.
2. A2, A3, A4, Tim B menyiapkan bahan masing-masing (tanpa build).
3. A1 menerapkan bahan satu per satu dan membangun ulang.
4. Tim B mengompilasi modul terhadap kernel hasil build A1 dan mengujinya (lihat `module/`).
5. Dokumentasi mengumpulkan bukti, lalu semua hasil dirapikan di folder ini.

## Aturan

- Jangan unggah `output/`, `dl/`, atau berkas `.img` dan `.iso`.
- Tiap anggota commit dari akun GitHub sendiri dengan pesan yang jelas.
- Deklarasi penggunaan AI dicantumkan di laporan.
