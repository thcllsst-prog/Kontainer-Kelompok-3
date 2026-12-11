# A3: Rootfs dan Paket (Tahap 2 Buildroot)

Penanggung jawab: Nur fadilah (NIM 251011115)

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
| `runc --version` | ISI | screenshot |
| `ip a` | ISI | screenshot |
| perintah libcgroup | ISI | screenshot |

## Masalah yang muncul
- (isi kalau ada)
