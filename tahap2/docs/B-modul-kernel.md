# B2 Uji Modul

## Tujuan modul
Menguji pemuatan dan pelepasan modul kernel di QEMU serta memeriksa informasi namespace dan cgroup.

## Perintah yang dijalankan
- insmod /lib/modules/kontaineros_nsinfo.ko
- dmesg | tail
- ls -l /dev/nsinfo
- cat /dev/nsinfo
- ls -l /proc/self/ns/
- unshare -u -p -n -f sh
- rmmod kontaineros_nsinfo
- dmesg | tail

## Hasil
Keluaran `cat /dev/nsinfo`:
- PID (global): 128
- PID (namespace): 128
- Comm: cat
- Hostname: kontaineros
- uts ns: 4026531838
- ipc ns: 4026531839
- pid ns: 4026531836
- net ns: 4026531833
- user ns: 4026531837
- cgroup ns: 4026531835
- cgroup: /

Keluaran `dmesg`:
- kontaineros_nsinfo: loading out-of-tree module taints kernel.
- nsinfo: dimuat
- nsinfo: dilepas

## Kendala dan cara mengatasinya
- Muncul `unshare: not found` saat menjalankan

## Catatan Image & Penyesuaian Uji
- Image images-FINAL-v2-unshare.tar.gz dari A1 belum memuat kontaineros_nsinfo.ko, jadi images/rootfs.ext2 disalin ke rootfs-uji.ext2, di-mount, lalu modul dimasukkan ke /lib/modules/ sebelum boot QEMU.
- Di shell QEMU, mount -t proc proc /proc dijalankan sebelum insmod /lib/modules/kontaineros_nsinfo.ko.

## Hasil Pengujian Aktual
- Sebelum unshare: PID global 37, PID ns 37, Hostname (none), uts ns: 4026531838, pid ns: 4026531836, net ns: 4026531833.
- Sesudah unshare -u -p -n -m -f sh + hostname kontainer: PID global 42, PID ns 4, Hostname kontainer, uts ns: 4026532102, pid ns: 4026532103, net ns: 4026532104.
- rmmod & dmesg | tail: belum sempat di-screenshot di sesi ini.

## Bukti Screenshot
![Hasil uji nsinfo sebelum dan sesudah unshare](nsinfo-qemu.jpeg)
