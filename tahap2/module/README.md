# Modul kernel (Bagian B)

Kerangka char device `/dev/nsinfo` yang menampilkan informasi namespace dan cgroup proses pembaca.
**Belum dikompilasi dan belum diuji.** Tim B mencocokkannya dengan teks B3 di PDF.

## Pembagian

- **B-1:** kerangka modul (daftar char device, node `/dev/nsinfo`, `module_init` dan `module_exit`). Sudah ada di `kontaineros_nsinfo.c`; perbaiki bila gagal kompilasi.
- **B-2:** isi informasi yang dikembalikan `read` (fungsi `nsinfo_read`), sesuai teks B3.

## Mengompilasi

```bash
cd module
make BR=/path/ke/buildroot
```

Syarat: A1 sudah membangun Buildroot (folder `output/build/linux-<versi>` dan `output/host` ada),
dan kernel mengaktifkan modul, namespace, dan cgroup (koordinasi dengan A2).

## Menguji di QEMU

```sh
insmod kontaineros_nsinfo.ko
cat /dev/nsinfo
dmesg | tail
rmmod kontaineros_nsinfo
```

Bandingkan hasil di proses biasa dan di dalam namespace lain bila alatnya tersedia (misalnya `unshare`).
Simpan keluaran perintah dan screenshot sebagai bukti di `../docs/`.

## Bila kompilasi gagal

API kernel berbeda antar versi. Baca sumber kernel yang dipakai (`output/build/linux-<versi>/`),
cari header dan nama field yang benar, lalu perbaiki. Catat apa yang diubah dan alasannya.
