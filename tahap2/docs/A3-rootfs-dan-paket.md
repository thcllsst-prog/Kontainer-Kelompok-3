# A3: Rootfs dan Paket (Tahap 2 Buildroot)

Penanggung jawab: Nur fadillah (NIM 251011115)

## Info dasar
- Versi Buildroot: ISI_DENGAN_VERSI_KELOMPOK
- Sistem init: BusyBox init (sesuai tabel kelompok)

## Paket yang dipilih

| Paket | Nama opsi Buildroot | Fungsi | Alasan dipilih | Dependensi |
|---|---|---|---|---|
| runc | `BR2_PACKAGE_RUNC` | Alat baris perintah untuk membuat dan menjalankan container sesuai standar OCI | Dasar untuk menjalankan container dan menguji namespace dan cgroup | Dukungan Go di host (`BR2_PACKAGE_HOST_GO_TARGET_ARCH_SUPPORTS`, `BR2_PACKAGE_HOST_GO_TARGET_CGO_LINKING_SUPPORTS`), toolchain dengan thread (`BR2_TOOLCHAIN_HAS_THREADS`) |
| iproute2 | `BR2_PACKAGE_IPROUTE2` | Alat routing dan pengaturan jaringan di kernel, termasuk perintah `ip` dan `tc` | Untuk melihat dan mengatur jaringan, termasuk namespace jaringan | Prosesor dengan MMU (`BR2_USE_MMU`), header kernel toolchain minimal 3.4 (`BR2_TOOLCHAIN_HEADERS_AT_LEAST_3_4`) |
| libcgroup | `BR2_PACKAGE_LIBCGROUP` dan `BR2_PACKAGE_LIBCGROUP_TOOLS` | Pustaka untuk mengelola cgroup di Linux, plus alat baris perintahnya | Membatasi sumber daya (CPU, memori) untuk container | Toolchain dengan C++ (`BR2_INSTALL_LIBSTDCPP`) dan thread (`BR2_TOOLCHAIN_HAS_THREADS`) |

Catatan:
- runc membutuhkan Go (`select BR2_PACKAGE_HOST_GO`), sehingga waktu build bertambah.
- `BR2_PACKAGE_LIBCGROUP_TOOLS` perlu diaktifkan agar perintah cgroup ada di sistem.

## Kebutuhan kernel (koordinasi dengan A2)
Kernel tidak boleh mematikan dukungan modul (`CONFIG_MODULES`), namespace, dan cgroup, karena paket di atas, terutama runc, membutuhkannya.

## Verifikasi setelah A1 build

| Perintah | Hasil | Bukti |
|---|---|---|
| `runc --version` | runc version 1.5.3 | <img width="817" height="517" alt="runc --version" src="https://github.com/user-attachments/assets/632c6398-33f4-471d-bf5a-57161181a634" /> |
| `ip a` | Muncul `lo` dan `eth0` (10.0.2.15) | <img width="763" height="501" alt="ip a" src="https://github.com/user-attachments/assets/84be8f6d-730b-4d6a-9f61-67f2a9171100" /> |
| `cgget -h` | Muncul bantuan cgget, libcgroup terpasang | <img width="760" height="501" alt="cgget -h" src="https://github.com/user-attachments/assets/fbd257e1-9155-4d8f-ae08-6391c712ac20" /> |

## Pembagian kerja
- Pemilihan paket, alasan, dan penulisan catatan A3: Nur Fadillah
- Pengujian di QEMU dan screenshot: Nirga, dilanjutkan dari proses yang dimulai di laptop Nur Fadillah

## Masalah yang muncul
- (isi kalau ada)
