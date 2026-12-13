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
