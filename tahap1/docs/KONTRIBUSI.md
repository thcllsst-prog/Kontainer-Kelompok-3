# Log Kontribusi - Kelompok 3 (Distro Pengembang Container)

> Isi tabel ini dengan data anggota yang sebenarnya. Samakan dengan riwayat commit Git (`git log --author`).

## Anggota dan peran

| Nama | NIM | Akun Git | Peran utama |
|---|---|---|---|
| Nurkayla Safitri | 251011005 | thcllsst-prog | Koordinator kelompok. Tahap 1: konfigurasi live-build, build ISO, dan tampilan KontainerOS |
| Siti Fauziah Amalia | 251011031 | stfauziahamalia | Tahap 2, A1 Builder (build Buildroot dan run.sh) |
| Nirga Hayu Saputri | 251011047 | 	Nirganaaaaa | Tahap 2, A1 Builder (build ulang dan pengujian di QEMU) |
| Nia Ramadhani	| 251011046 | NiaRamadhaniWajoo | Tahap 2, A2 Kernel (konfigurasi dan ukuran kernel) |
| Nur Fadillah | 251011115 | 	nurfadillah9229-rgb | Tahap 2, A3 Rootfs dan paket |
| Nadilla Rahma Idris | 251011019 | ndilla019 | Tahap 2, A4 Kustomisasi (overlay, banner, pengguna non-root) | 
| Bintang | 251011130 | bintanggg277 | Tahap 2, B1 Kode modul kernel |
| Suhartini | 251011044 | Tittie01 | Tahap 2, B2 Uji modul kernel |

## Rincian kontribusi

| Tanggal | Anggota | Kegiatan | Bukti (commit / berkas) |
|---|---|---|---|
| 13-14 Nov 2026 | Nurkayla Safitri | Menyiapkan konfigurasi live-build (daftar paket, hook branding, locale, skrip first-login) dan membangun ISO pertama di container Debian 12 | 'auto/', 'config/', 'build.sh' |
| 14-15 Nov 2026 | Nurkayla Safitri | Menguji ISO v2 di VirtualBox: boot live, instal ke disk, boot dari disk; menemukan bug paket 'user-setup' dan 'apparmor' | 'docs/PAKET.md' (bagian dampak '--apt-recommends false') |
| 16 Nov 2026 | Nurkayla Safitri | Membangun ISO v3 dengan perbaikan paket, wallpaper, dan skrip 'kontaineros-collect-data.sh' | 'config/package-lists/', 'config/includes.chroot/usr/local/bin/' |
| 18 Nov 2026 | Nurkayla Safitri | Menguji ISO v3 (live, Docker, Podman), membuat repo Github, dan mengunggah konfigurasi Tahap 1 | repositori ini |
| 13 Des 2026 | Nurkayla Safitri | Merancang dan menguji tampilan KontainerOS: layar login (LightDM), wallpaper dan latar login, panel atas, dock peluncur, menu aplikasi Whisker, tema Arc-Dark dan ikon Papirus, warna terminal, prompt, dan banner. Membuat skrip uji-tampilan.sh agar tampilan bisa dicoba di VM tanpa membangun ulang ISO, dan menguji serta memperbaiki ikon dock langsung di VM | tahap1/docs/TAMPILAN.md, tahap1/uji-tampilan.sh, tahap1/config/ (hook 0015-tampilan, folder tampilan/) |

## Catatan kendala dan pembelajaran Tahap 1

- Paket yang hanya berstatus "Recommends" tidak terpasang karena `--apt-recommends false`:
  `user-setup` (pengguna live tidak terbentuk) dan `apparmor` (Docker gagal menjalankan container). Lihat `docs/PAKET.md`.
- Build live-build di dalam container Debian 12 lebih andal daripada di Ubuntu host.
  Menghentikan build di tengah jalan lalu melanjutkannya membuat chroot rusak; gunakan `lb clean` lalu bangun ulang.
- Spesifikasi VM kecil (RAM 3 GB) membuat build lambat dan layar VM sempat membeku.

## Penggunaan alat bantu AI (wajib dideklarasikan)

Konfigurasi awal live-build, hook, dan skrip dibuat dengan bantuan Claude (Anthropic).
Anggota kelompok menjalankan build, menguji ISO di VirtualBox, menemukan dan memperbaiki galat
(paket yang hilang, nama monitor wallpaper, dsb.), dan mempelajari tiap berkas untuk demo.
Sesuaikan paragraf ini dengan keadaan yang sebenarnya.
