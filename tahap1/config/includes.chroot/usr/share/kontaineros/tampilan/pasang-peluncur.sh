#!/bin/sh
# Membuat peluncur dock KontainerOS dari berkas .desktop bawaan aplikasi.
# Ikon ditulis sebagai jalur berkas langsung (bukan nama ikon) karena pencarian lewat tema
# terbukti gagal untuk sebagian ikon di dock. Dipakai oleh hook 0015 dan uji-tampilan.sh.
# Pemakaian: sh pasang-peluncur.sh FOLDER_PANEL     (mis. ~/.config/xfce4/panel)
DEST="${1:?Pemakaian: pasang-peluncur.sh FOLDER_PANEL}"
APPS="${APPS:-/usr/share/applications}"
PAPIRUS="${PAPIRUS:-/usr/share/icons/Papirus}"
LAIN="${LAIN:-/usr/share/icons/Adwaita /usr/share/icons/hicolor /usr/share/pixmaps}"

# Cetak jalur berkas SVG pertama yang benar-benar ada (tautan rusak dilewati)
ikon_svg() {
	for n in "$@"; do
		for u in 48x48 64x64 32x32 22x22; do
			p=$(find -L "$PAPIRUS/$u" -name "$n.svg" -type f 2>/dev/null | head -n 1)
			if [ -n "$p" ]; then echo "$p"; return 0; fi
		done
	done
	return 1
}

# Sama, tetapi berkas PNG (dipakai untuk Pengaturan, yang SVG-nya tidak terbaca di dock)
ikon_png() {
	for n in "$@"; do
		p=$(find -L $LAIN -type f -name "$n.png" 2>/dev/null | grep -E '48|64|32' | head -n 1)
		if [ -n "$p" ]; then echo "$p"; return 0; fi
	done
	return 1
}

# pasang ID POLA-DESKTOP NAMA-TARGET svg|png NAMA-IKON...
pasang() {
	id=$1; pola=$2; target=$3; mode=$4; shift 4
	src=$(ls $APPS/$pola 2>/dev/null | head -n 1)
	if [ -z "$src" ]; then echo "lewati: $pola tidak ada"; return 0; fi
	mkdir -p "$DEST/launcher-$id"
	f="$DEST/launcher-$id/$target"
	cp "$src" "$f"
	sed -i '/^X-XfceSettingsManagerHidden/d;/^OnlyShowIn/d' "$f"
	if [ "$mode" = png ]; then ikon=$(ikon_png "$@") || ikon=""; else ikon=$(ikon_svg "$@") || ikon=""; fi
	if [ -n "$ikon" ]; then
		sed -i "s|^Icon=.*|Icon=$ikon|" "$f"
		echo "ok: $target ($ikon)"
	else
		echo "ikon tidak ketemu untuk $target, dipakai ikon bawaan berkas"
	fi
}

pasang 10 'xfce4-terminal.desktop'     ko-terminal.desktop   svg org.xfce.terminal utilities-terminal
pasang 11 'thunar.desktop'             ko-berkas.desktop     svg org.xfce.thunar system-file-manager
pasang 12 'firefox-esr.desktop'        ko-browser.desktop    svg firefox-esr firefox
pasang 13 '*ousepad*.desktop'          ko-editor.desktop     svg org.xfce.mousepad accessories-text-editor
pasang 14 '*taskmanager*.desktop'      ko-monitor.desktop    svg org.xfce.taskmanager utilities-system-monitor
pasang 15 '*settings-manager*.desktop' ko-pengaturan.desktop png preferences-system applications-system preferences-desktop
exit 0
