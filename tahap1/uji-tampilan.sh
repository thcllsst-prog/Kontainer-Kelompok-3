#!/usr/bin/env bash
# Mencoba tampilan baru di KontainerOS yang SUDAH berjalan (live atau terpasang),
# tanpa membangun ulang ISO. Jalankan dari folder tahap1:   bash uji-tampilan.sh
# Perlu internet (apt) dan sudo. Setelah selesai: logout, lalu login lagi.
set -euo pipefail
cd "$(dirname "$0")/config/includes.chroot"

echo "[1/4] Memasang paket tampilan..."
sudo apt-get update
sudo apt-get install -y arc-theme papirus-icon-theme fonts-inter fonts-jetbrains-mono neofetch \
	xfce4-whiskermenu-plugin librsvg2-bin

echo "[2/4] Menyalin berkas sistem..."
sudo mkdir -p /usr/share/backgrounds/kontaineros /usr/share/kontaineros
sudo cp -r usr/share/kontaineros/. /usr/share/kontaineros/
sudo cp usr/share/backgrounds/kontaineros/*.svg /usr/share/backgrounds/kontaineros/
# tema dan pengaturan XFCE tingkat sistem (menggabung, tidak menghapus berkas lain)
sudo cp -r etc/xdg/xfce4/. /etc/xdg/xfce4/
sudo cp etc/lightdm/lightdm-gtk-greeter.conf /etc/lightdm/lightdm-gtk-greeter.conf
for n in wallpaper login; do
	sudo rsvg-convert -w 1920 -h 1080 "/usr/share/backgrounds/kontaineros/$n.svg" \
		-o "/usr/share/backgrounds/kontaineros/$n.png"
done

echo "[3/4] Menerapkan ke pengguna $USER (berkas lama dicadangkan dengan akhiran .bak-*)..."
D="$HOME/.config/xfce4"
X="$D/xfconf/xfce-perchannel-xml"
mkdir -p "$X" "$D/terminal" "$D/panel"
for f in "$X/xsettings.xml" "$X/xfwm4.xml" "$X/xfce4-panel.xml" \
	"$D/terminal/terminalrc" "$D/panel/whiskermenu-1.rc"; do
	if [ -f "$f" ]; then mv "$f" "$f.bak-$(date +%s)"; fi
done
cp etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml "$X/"
cp usr/share/kontaineros/tampilan/xfce4-panel.xml "$X/"
cp usr/share/kontaineros/tampilan/terminalrc "$D/terminal/"
cp usr/share/kontaineros/tampilan/whiskermenu-1.rc "$D/panel/"
sh usr/share/kontaineros/tampilan/pasang-peluncur.sh "$D/panel"

echo "[4/4] Prompt dan banner terminal..."
if ! grep -q 'Tampilan KontainerOS' "$HOME/.bashrc" 2>/dev/null; then
	cat usr/share/kontaineros/tampilan/bashrc-tambahan.sh >> "$HOME/.bashrc"
fi

echo
echo "Selesai. WAJIB logout lalu login lagi (menu panel > Log Out) supaya panel dan tema baru aktif."
echo "Buka terminal untuk melihat prompt dan banner."
echo "Untuk membatalkan: pulihkan berkas *.bak-* di $X dan $D/panel, lalu hapus blok 'Tampilan KontainerOS' dari ~/.bashrc."
