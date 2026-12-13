# Tampilan KontainerOS (login, desktop, terminal)

Tema: biru container bersih. Semua pengaturan ada di `config/` dan ikut dibangun ke ISO.

| Bagian | Berkas | Isi |
|---|---|---|
| Layar login | `config/includes.chroot/etc/lightdm/lightdm-gtk-greeter.conf`, `.../backgrounds/kontaineros/login.svg` | Latar biru, tema Arc-Dark, ikon Papirus-Dark, font Inter, jam dan menu daya di bilah atas, logo KontainerOS sebagai avatar bawaan |
| Wallpaper | `.../backgrounds/kontaineros/wallpaper.svg` | Nama distro, tumpukan kontainer, daftar alat. Diubah ke PNG oleh hook `0010` |
| Tema dan font XFCE | `.../etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml`, `xfwm4.xml` | Arc-Dark (jendela dan aplikasi), Papirus-Dark (ikon), Inter (antarmuka), JetBrains Mono (monospace) |
| Panel dan dock | `.../usr/share/kontaineros/tampilan/xfce4-panel.xml`, `whiskermenu-1.rc`, `pasang-peluncur.sh` | Bilah atas tipis (menu Whisker berlogo, jendela terbuka, baki sistem, jam, aksi) dan dock peluncur di tengah bawah (terminal, berkas, peramban, editor, monitor, pengaturan) |
| Ikon desktop | `.../etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml` | Ikon Rumah, Sistem Berkas, dan Tempat Sampah disembunyikan agar tidak menutupi tulisan wallpaper |
| Terminal | `.../usr/share/kontaineros/tampilan/terminalrc`, `bashrc-tambahan.sh`, `logo-ascii.txt` | Warna biru gelap, prompt dua baris (panah merah bila perintah gagal), banner `neofetch` dengan logo kontainer |
| Penyalinan ke pengguna baru | `config/hooks/live/0015-tampilan.hook.chroot` | Membuat `login.png`, menyalin panel dan terminal ke `/etc/skel`, menambah prompt ke `.bashrc` |
| Paket | `config/package-lists/30-tampilan.list.chroot` | `arc-theme`, `papirus-icon-theme`, `fonts-inter`, `fonts-jetbrains-mono`, `neofetch`, `xfce4-whiskermenu-plugin` |

## Mencoba tanpa membangun ulang ISO

Di KontainerOS yang sudah berjalan (perlu internet dan sudo), dari folder `tahap1`:

```bash
bash uji-tampilan.sh
```

Lalu **logout dan login lagi** (tema dan panel baru baru aktif setelah itu). Berkas pengguna lama dicadangkan dengan akhiran `.bak-*`.

## Catatan teknis dock

Peluncur dock dibuat oleh `pasang-peluncur.sh` dari berkas `.desktop` bawaan tiap aplikasi, dengan ikon
ditulis sebagai jalur berkas langsung. Cara awal (nama ikon tulisan tangan dan berkas di
`/etc/xdg/xfce4/panel/`) membuat semua ikon dock menjadi roket hijau di VM, jadi diganti.
Ikon Pengaturan memakai PNG karena SVG-nya tidak terbaca oleh dock.

## Bila ada yang bermasalah

- Nama paket tidak ditemukan saat build: hapus `config/package-lists/30-tampilan.list.chroot`.
  Tema akan kembali ke bawaan (Adwaita), yang lain tetap jalan.
- Dock atau panel aneh: hapus `~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml`, lalu login ulang.
- Banner terminal mengganggu: hapus blok `Tampilan KontainerOS` di akhir `~/.bashrc`.

## Catatan

Dibuat dengan bantuan Claude (Anthropic) untuk merancang dan menulis konfigurasi.
Hasilnya perlu diuji di VM sebelum dipakai.
