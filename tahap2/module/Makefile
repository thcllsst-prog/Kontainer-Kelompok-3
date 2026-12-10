# Makefile modul kernel (out-of-tree), dikompilasi terhadap kernel hasil build Buildroot.
#
# Pemakaian (setelah A1 selesai membangun):
#   make BR=/path/ke/buildroot
# Hasilnya: kontaineros_nsinfo.ko. Salin ke ../overlay/root/ lalu bangun ulang rootfs,
# atau salin ke sistem QEMU yang sedang berjalan.
#
# Versi kernel yang dikompilasi harus SAMA dengan yang berjalan di QEMU.

BR ?= ../../buildroot

# Folder kernel hasil build Buildroot (nama folder memuat versi; ambil yang ada)
KDIR ?= $(firstword $(wildcard $(BR)/output/build/linux-[0-9]*))
CROSS ?= $(BR)/output/host/bin/x86_64-buildroot-linux-gnu-

obj-m += kontaineros_nsinfo.o

all:
	@test -n "$(KDIR)" || { echo "Folder kernel tidak ditemukan di $(BR)/output/build"; exit 1; }
	$(MAKE) -C $(KDIR) M=$(CURDIR) ARCH=x86_64 CROSS_COMPILE=$(CROSS) modules

clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR) ARCH=x86_64 clean
