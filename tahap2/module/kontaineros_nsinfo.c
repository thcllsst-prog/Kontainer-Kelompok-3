// SPDX-License-Identifier: GPL-2.0
/*
 * Kerangka modul kernel untuk Bagian B (jenis B3 menurut catatan kelompok):
 * char device /dev/nsinfo yang saat dibaca menampilkan informasi namespace dan cgroup
 * dari proses yang membacanya.
 *
 * STATUS: BELUM DIKOMPILASI DAN BELUM DIUJI. Tim B wajib mencocokkan isinya dengan teks B3 di PDF
 * dan memperbaiki sesuai API kernel yang dipakai Buildroot (cek sumber di output/build/linux-<versi>/).
 */
#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/fs.h>
#include <linux/cdev.h>
#include <linux/device.h>
#include <linux/uaccess.h>
#include <linux/version.h>
#include <linux/sched.h>
#include <linux/nsproxy.h>
#include <linux/pid_namespace.h>
#include <linux/utsname.h>
#include <linux/ipc_namespace.h>
#include <net/net_namespace.h>
#include <linux/cgroup.h>

#define DEV_NAME "nsinfo"

static dev_t devno;
static struct cdev nsinfo_cdev;
static struct class *nsinfo_class;

static ssize_t nsinfo_read(struct file *f, char __user *ubuf, size_t len, loff_t *off)
{
	char kbuf[512];
	int n;
	struct nsproxy *nsp = current->nsproxy;
	u64 cgid = 0;

	/* ID cgroup (hierarki v2) dari proses pembaca. Jalur teks lengkap bisa dibaca dari
	 * /proc/<pid>/cgroup di user space; menambahkannya dari kernel adalah tugas lanjutan. */
	rcu_read_lock();
	cgid = cgroup_id(task_dfl_cgroup(current));
	rcu_read_unlock();

	/* TODO (B-2): sesuaikan isi dengan teks B3 di PDF. Namespace mount tidak diambil karena
	 * strukturnya tidak diekspos ke modul; kalau diminta, cari cara lain (mis. lewat /proc/<pid>/ns). */
	n = scnprintf(kbuf, sizeof(kbuf),
		"pid=%d comm=%s\n"
		"pid_ns=%u\n"
		"uts_ns=%u\n"
		"ipc_ns=%u\n"
		"net_ns=%u\n"
		"cgroup_id=%llu\n",
		current->pid, current->comm,
		task_active_pid_ns(current)->ns.inum,
		nsp->uts_ns->ns.inum,
		nsp->ipc_ns->ns.inum,
		nsp->net_ns->ns.inum,
		(unsigned long long)cgid);

	return simple_read_from_buffer(ubuf, len, off, kbuf, n);
}

static const struct file_operations nsinfo_fops = {
	.owner = THIS_MODULE,
	.read  = nsinfo_read,
};

static int __init nsinfo_init(void)
{
	int ret = alloc_chrdev_region(&devno, 0, 1, DEV_NAME);

	if (ret)
		return ret;

	cdev_init(&nsinfo_cdev, &nsinfo_fops);
	nsinfo_cdev.owner = THIS_MODULE;
	ret = cdev_add(&nsinfo_cdev, devno, 1);
	if (ret)
		goto err_region;

	/* class_create() kehilangan argumen owner sejak kernel 6.4 */
#if LINUX_VERSION_CODE >= KERNEL_VERSION(6, 4, 0)
	nsinfo_class = class_create(DEV_NAME);
#else
	nsinfo_class = class_create(THIS_MODULE, DEV_NAME);
#endif
	if (IS_ERR(nsinfo_class)) {
		ret = PTR_ERR(nsinfo_class);
		goto err_cdev;
	}

	if (IS_ERR(device_create(nsinfo_class, NULL, devno, NULL, DEV_NAME))) {
		ret = -ENODEV;
		goto err_class;
	}

	pr_info("nsinfo: /dev/%s siap (major %d)\n", DEV_NAME, MAJOR(devno));
	return 0;

err_class:
	class_destroy(nsinfo_class);
err_cdev:
	cdev_del(&nsinfo_cdev);
err_region:
	unregister_chrdev_region(devno, 1);
	return ret;
}

static void __exit nsinfo_exit(void)
{
	device_destroy(nsinfo_class, devno);
	class_destroy(nsinfo_class);
	cdev_del(&nsinfo_cdev);
	unregister_chrdev_region(devno, 1);
	pr_info("nsinfo: dilepas\n");
}

module_init(nsinfo_init);
module_exit(nsinfo_exit);

MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("KontainerOS: char device info namespace dan cgroup (kerangka)");
MODULE_AUTHOR("Kelompok 3");
