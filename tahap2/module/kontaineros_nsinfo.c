// SPDX-License-Identifier: GPL-2.0
#include <linux/module.h>
#include <linux/fs.h>
#include <linux/cdev.h>
#include <linux/device.h>
#include <linux/slab.h>
#include <linux/uaccess.h>
#include <linux/sched.h>
#include <linux/nsproxy.h>
#include <linux/utsname.h>
#include <linux/ipc_namespace.h>
#include <linux/pid_namespace.h>
#include <linux/user_namespace.h>
#include <linux/cgroup.h>
#include <net/net_namespace.h>

static dev_t devno;
static struct cdev nscdev;
static struct class *nsclass;

static ssize_t nsinfo_read(struct file *f, char __user *ubuf, size_t len, loff_t *off)
{
    struct nsproxy *ns = current->nsproxy;
    struct cgroup *cg;
    char *buf, *path;
    ssize_t ret;
    int n;

    buf = kmalloc(PAGE_SIZE, GFP_KERNEL);
    path = kzalloc(512, GFP_KERNEL);
    if (!buf || !path) {
        ret = -ENOMEM;
        goto out;
    }

    rcu_read_lock();
    cg = task_dfl_cgroup(current);
    cgroup_path(cg, path, 512);
    rcu_read_unlock();

    n = scnprintf(buf, PAGE_SIZE,
        "PID (global): %d\nPID (namespace): %d\nComm: %s\nHostname: %s\n"
        "uts ns: %u\nipc ns: %u\npid ns: %u\nnet ns: %u\n"
        "user ns: %u\ncgroup ns: %u\ncgroup: %s\n",
        task_pid_nr(current), task_pid_vnr(current), current->comm,
        ns->uts_ns->name.nodename,
        ns->uts_ns->ns.inum, ns->ipc_ns->ns.inum,
        task_active_pid_ns(current)->ns.inum, ns->net_ns->ns.inum,
        current_user_ns()->ns.inum, ns->cgroup_ns->ns.inum, path);

    ret = simple_read_from_buffer(ubuf, len, off, buf, n);
out:
    kfree(path);
    kfree(buf);
    return ret;
}

static const struct file_operations fops = {
    .owner = THIS_MODULE,
    .read = nsinfo_read,
};

static int __init nsinfo_init(void)
{
    struct device *dev;
    int ret;

    ret = alloc_chrdev_region(&devno, 0, 1, "nsinfo");
    if (ret)
        return ret;

    cdev_init(&nscdev, &fops);
    ret = cdev_add(&nscdev, devno, 1);
    if (ret)
        goto err_region;

    nsclass = class_create("nsinfo");
    if (IS_ERR(nsclass)) {
        ret = PTR_ERR(nsclass);
        goto err_cdev;
    }

    dev = device_create(nsclass, NULL, devno, NULL, "nsinfo");
    if (IS_ERR(dev)) {
        ret = PTR_ERR(dev);
        goto err_class;
    }

    pr_info("nsinfo: dimuat\n");
    return 0;

err_class:
    class_destroy(nsclass);
err_cdev:
    cdev_del(&nscdev);
err_region:
    unregister_chrdev_region(devno, 1);
    return ret;
}

static void __exit nsinfo_exit(void)
{
    device_destroy(nsclass, devno);
    class_destroy(nsclass);
    cdev_del(&nscdev);
    unregister_chrdev_region(devno, 1);
    pr_info("nsinfo: dilepas\n");
}

module_init(nsinfo_init);
module_exit(nsinfo_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("KontainerOS: char device info namespace dan cgroup");
MODULE_AUTHOR("Kelompok 3");
