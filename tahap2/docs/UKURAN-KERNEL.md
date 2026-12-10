# Perbandingan ukuran kernel (A2)

Cara mengukur: `ls -l output/images/bzImage` (cek nama berkas di `output/images/`) setelah tiap build.

| Konfigurasi | Ukuran (byte) | Selisih terhadap bawaan | Boot berhasil? |
|---|---|---|---|
| Bawaan (`qemu_x86_64_defconfig`) | ISI | - | ISI |
| Kustom (setelah fitur dimatikan) | ISI | ISI | ISI |

## Fitur yang dimatikan

| Opsi kernel | Alasan dimatikan |
|---|---|
| ISI | ISI |

## Fitur yang sengaja dipertahankan

Dukungan modul (`CONFIG_MODULES`), namespace dan cgroup (dibutuhkan runc dan Bagian B),
`devtmpfs`, driver virtio, konsol serial, dan filesystem rootfs.
