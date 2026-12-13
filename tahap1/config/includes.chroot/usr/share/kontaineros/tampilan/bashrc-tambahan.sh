
# --- Tampilan KontainerOS ---
# Prompt dua baris: pengguna@host lokasi, lalu panah. Panah jadi merah bila perintah terakhir gagal.
__ko_prompt() {
	local ec=$?
	local panah='\[\e[38;5;75m\]'
	[ "$ec" -ne 0 ] && panah='\[\e[38;5;203m\]'
	local simbol='❯'
	[ "${TERM:-}" = "linux" ] && simbol='>'
	PS1="\[\e[1;38;5;75m\]\u\[\e[0m\]\[\e[38;5;244m\]@\[\e[0m\]\[\e[38;5;81m\]\h\[\e[0m\] \[\e[38;5;252m\]\w\[\e[0m\]\n${panah}${simbol}\[\e[0m\] "
}
PROMPT_COMMAND=__ko_prompt

# Banner info sistem, sekali per terminal (tidak diulang di shell bersarang).
if [ -z "${KO_BANNER:-}" ] && [ -t 1 ] && command -v neofetch >/dev/null 2>&1 \
	&& [ -f /usr/share/kontaineros/logo-ascii.txt ]; then
	export KO_BANNER=1
	neofetch --source /usr/share/kontaineros/logo-ascii.txt --ascii_colors 4 6 2>/dev/null
fi
