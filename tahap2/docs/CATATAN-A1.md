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
