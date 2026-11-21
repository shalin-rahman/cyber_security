# SEED Labs: Firewall Exploration Lab

**Copyright © 2006 - 2021 by Wenliang Du.**  
This work is licensed under a Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License. If you remix, transform, or build upon the material, this copyright notice must be left intact, or reproduced in a way that is reasonable to the medium in which the work is being re-published.

---

## 3 Task 1: Implementing a Simple Firewall

In this task, we will implement a simple packet filtering type of firewall, which inspects each incoming and outgoing packets, and enforces the firewall policies set by the administrator. Since the packet processing is done within the kernel, the filtering must also be done within the kernel. Therefore, it seems that implementing such a firewall requires us to modify the Linux kernel. In the past, this had to be done by modifying and rebuilding the kernel. The modern Linux operating systems provide several new mechanisms to facilitate the manipulation of packets without rebuilding the kernel image. These two mechanisms are Loadable Kernel Module (LKM) and Netfilter.

> **Notes about containers:** Since all the containers share the same kernel, kernel modules are global. Therefore, if we set a kernel module from a container, it affects all the containers and the host. For this reason, it does not matter where you set the kernel module. In this lab, we will just set the kernel module from the host VM.  
> Another thing to keep in mind is that containers’ IP addresses are virtual. Packets going to these virtual IP addresses may not traverse the same path as what is described in the Netfilter document. Therefore, in this task, to avoid confusion, we will try to avoid using those virtual addresses. We do most tasks on the host VM. The containers are mainly for the other tasks.

### 3.1 Task 1.A: Implement a Simple Kernel Module

LKM allows us to add a new module to the kernel at the runtime. This new module enables us to extend the functionalities of the kernel, without rebuilding the kernel or even rebooting the computer. The packet filtering part of a firewall can be implemented as an LKM. In this task, we will get familiar with LKM.

The following is a simple loadable kernel module. It prints out `"Hello World!"` when the module is loaded; when the module is removed from the kernel, it prints out `"Bye-bye World!."`. The messages are not printed out on the screen; they are actually printed into the `/var/log/syslog` file. You can use `"dmesg"` to view the messages.

#### Listing 1: `hello.c` (included in the lab setup files)

```c
#include <linux/module.h>
#include <linux/kernel.h>

int initialization(void)
{
    printk(KERN_INFO "Hello World!\n");
    return 0;
}

void cleanup(void)
{
    printk(KERN_INFO "Bye-bye World!.\n");
}

module_init(initialization);
module_exit(cleanup);
```

We now need to create `Makefile`, which includes the following contents (the file is included in the lab setup files). Just type `make`, and the above program will be compiled into a loadable kernel module (if you copy and paste the following into `Makefile`, make sure replace the spaces before the make commands with a tab).

```makefile
obj-m += hello.o

all:
	make -C /lib/modules/$(shell uname -r)/build M=$(PWD) modules

clean:
	make -C /lib/modules/$(shell uname -r)/build M=$(PWD) clean
```

The generated kernel module is in `hello.ko`. You can use the following commands to load the module, list all modules, and remove the module. Also, you can use `"modinfo hello.ko"` to show information about a Linux Kernel module.

```bash
$ sudo insmod hello.ko     (inserting a module)
$ lsmod | grep hello       (list modules)
$ sudo rmmod hello         (remove the module)
$ dmesg                    (check the messages)
$ sudo dmesg               (in Ubuntu 22.04, this command requires superuser privilege)
```

**Task.** Please compile this simple kernel module on your VM, and run it on the VM. For this task, we will not use containers. Please show your running results in the lab report.

**Note.** If you compile the kernel module on an Apple Silicon machine (inside a Ubuntu 22.04 VM), you may see an error message indicating that `gcc-12` is not installed. You can install it using the following command:

```bash
$ sudo apt install gcc-12
```

---

### 3.2 Task 1.B: Implement a Simple Firewall Using Netfilter

In this task, we will write our packet filtering program as an LKM, and then insert it into the packet processing path inside the kernel. This cannot be easily done in the past before the netfilter was introduced into the Linux.

Netfilter is designed to facilitate the manipulation of packets by authorized users. It achieves this goal by implementing a number of hooks in the Linux kernel. These hooks are inserted into various places, including the packet incoming and outgoing paths. If we want to manipulate the incoming packets, we simply need to connect our own programs (within LKM) to the corresponding hooks. Once an incoming packet arrives, our program will be invoked. Our program can decide whether this packet should be blocked or not; moreover, we can also modify the packets in the program.

In this task, you need to use LKM and Netfilter to implement a packet filtering module. This module will fetch the firewall policies from a data structure, and use the policies to decide whether packets should be blocked or not. We would like students to focus on the filtering part, the core of firewalls, so students are allowed to hardcode firewall policies in the program. Detailed guidelines on how to use Netfilter can be found in Chapter 17 of the SEED book. We will provide some guidelines in here as well.

**Hooking to Netfilter.** Using netfilter is quite straightforward. All we need to do is to hook our functions (in the kernel module) to the corresponding netfilter hooks. Here we show an example (the code is in `Labsetup/packet_filter`, but it may not be exactly the same as this example).

The structure of the code follows the structure of the kernel module implemented earlier. When the kernel module is added to the kernel, the `registerFilter()` function in the code will be invoked. Inside this function, we register two hooks to netfilter.

To register a hook, you need to prepare a hook data structure, and set all the needed parameters, the most important of which are a function name (Line ①) and a hook number (Line ②). The hook number is one of the 5 hooks in netfilter, and the specified function will be invoked when a packet has reached this hook. In this example, when a packet gets to the `LOCAL_IN` hook, the function `printInfo()` will be invoked (this function will be given later). Once the hook data structure is prepared, we attach the hook to netfilter in Line ③.

#### Listing 2: Register hook functions to netfilter

```c
static struct nf_hook_ops hook1, hook2;

int registerFilter(void) {
    printk(KERN_INFO "Registering filters.\n");

    // Hook 1
    hook1.hook = printInfo;                   // ①
    hook1.hooknum = NF_INET_LOCAL_IN;         // ②
    hook1.pf = PF_INET;
    hook1.priority = NF_IP_PRI_FIRST;
    nf_register_net_hook(&init_net, &hook1);  // ③

    // Hook 2
    hook2.hook = blockUDP;
    hook2.hooknum = NF_INET_POST_ROUTING;
    hook2.pf = PF_INET;
    hook2.priority = NF_IP_PRI_FIRST;
    nf_register_net_hook(&init_net, &hook2);

    return 0;
}

void removeFilter(void) {
    printk(KERN_INFO "The filters are being removed.\n");
    nf_unregister_net_hook(&init_net, &hook1);
    nf_unregister_net_hook(&init_net, &hook2);
}

module_init(registerFilter);
module_exit(removeFilter);
```

**Note for Ubuntu 20.04 VM:** The code in the 2nd edition of the SEED book was developed in Ubuntu 16.04. It needs to be changed slightly to work in Ubuntu 20.04. The change is in the hook registration and un-registration APIs. See the difference in the following:

```c
// Hook registration:
nf_register_hook(&nfho);                // For Ubuntu 16.04 VM
nf_register_net_hook(&init_net, &nfho);  // For Ubuntu 20.04 VM

// Hook unregistration:
nf_unregister_hook(&nfho);              // For Ubuntu 16.04 VM
nf_unregister_net_hook(&init_net, &nfho); // For Ubuntu 20.04 VM
```

**Hook functions.** We give an example of hook function below. It only prints out the packet information. When netfilter invokes a hook function, it passes three arguments to the function, including a pointer to the actual packet (`skb`). In the following code, Line ① shows how to retrieve the hook number from the `state` argument. In Line ②, we use `ip_hdr()` function to get the pointer for the IP header, and then use the `%pI4` format string specifier to print out the source and destination IP addresses in Line ③.

#### Listing 3: An example of hook function

```c
unsigned int printInfo(void *priv, struct sk_buff *skb,
                       const struct nf_hook_state *state)
{
    struct iphdr *iph;
    char *hook;

    switch (state->hook) {                   // ①
        case NF_INET_LOCAL_IN:
            printk("*** LOCAL_IN"); break;
        .. (code omitted) ...
    }

    iph = ip_hdr(skb);                       // ②
    printk(" %pI4 --> %pI4\n", &(iph->saddr), &(iph->daddr)); // ③

    return NF_ACCEPT;
}
```

If you need to get the headers for other protocols, you can use the following functions defined in various header files. The structure definition of these headers can be found inside the `/lib/modules/5.4.0-54-generic/build/include/uapi/linux` folder, where the version number in the path is the result of `"uname -r"`, so it may be different if the kernel version is different.

```c
struct iphdr *iph = ip_hdr(skb);       // (need to include <linux/ip.h>)
struct tcphdr *tcph = tcp_hdr(skb);     // (need to include <linux/tcp.h>)
struct udphdr *udph = udp_hdr(skb);     // (need to include <linux/udp.h>)
struct icmphdr *icmph = icmp_hdr(skb);  // (need to include <linux/icmp.h>)
```

**Blocking packets.** We also provide a hook function example to show how to block a packet, if it satisfies the specified condition. The following example blocks the UDP packets if their destination IP is `8.8.8.8` and the destination port is `53`. This means blocking the DNS query to the nameserver `8.8.8.8`.

#### Listing 4: Code example: blocking UDP

```c
unsigned int blockUDP(void *priv, struct sk_buff *skb,
                      const struct nf_hook_state *state)
{
    struct iphdr *iph;
    struct udphdr *udph;
    u32 ip_addr;
    char ip[16] = "8.8.8.8";

    // Convert the IPv4 address from dotted decimal to a 32-bit number
    in4_pton(ip, -1, (u8 *)&ip_addr, '\0', NULL);               // ①

    iph = ip_hdr(skb);
    if (iph->protocol == IPPROTO_UDP) {
        udph = udp_hdr(skb);
        if (iph->daddr == ip_addr && ntohs(udph->dest) == 53) { // ②
            printk(KERN_DEBUG " ****Dropping %pI4 (UDP), port %d\n",
                   &(iph->daddr), port);
            return NF_DROP;                                     // ③
        }
    }
    return NF_ACCEPT;                                           // ④
}
```

In the code above, Line ① shows, inside the kernel, how to convert an IP address in the dotted decimal format (i.e., a string, such as `1.2.3.4`) to a 32-bit binary (`0x01020304`), so it can be compared with the binary number stored inside packets. Line ② compares the destination IP address and port number with the values in our specified rule. If they match the rule, the `NF_DROP` will be returned to netfilter, which will drop the packet. Otherwise, the `NF_ACCEPT` will be returned, and netfilter will let the packet continue its journey (`NF_ACCEPT` only means that the packet is accepted by this hook function; it may still be dropped by other hook functions).

#### Tasks

The complete sample code is called `seedFilter.c`, which is included in the lab setup files (inside the `Files/packet_filter` folder). Please do the following tasks (do each of them separately):

1. Compile the sample code using the provided `Makefile`. Load it into the kernel, and demonstrate that the firewall is working as expected. You can use the following command to generate UDP packets to `8.8.8.8`, which is Google’s DNS server. If your firewall works, your request will be blocked; otherwise, you will get a response.
   ```bash
   dig @8.8.8.8 www.example.com
   ```

2. Hook the `printInfo` function to all of the netfilter hooks. Here are the macros of the hook numbers. Using your experiment results to help explain at what condition will each of the hook function be invoked.
   - `NF_INET_PRE_ROUTING`
   - `NF_INET_LOCAL_IN`
   - `NF_INET_FORWARD`
   - `NF_INET_LOCAL_OUT`
   - `NF_INET_POST_ROUTING`

3. Implement two more hooks to achieve the following: (1) preventing other computers to ping the VM, and (2) preventing other computers to telnet into the VM. Please implement two different hook functions, but register them to the same netfilter hook. You should decide what hook to use.

   Telnet’s default port is TCP port 23. To test it, you can start the containers, go to `10.9.0.5`, run the following commands (`10.9.0.1` is the IP address assigned to the VM; for the sake of simplicity, you can hardcode this IP address in your firewall rules):
   ```bash
   ping 10.9.0.1
   telnet 10.9.0.1
   ```

> **Important note:** Since we make changes to the kernel, there is a high chance that you would crash the kernel. Make sure you back up your files frequently, so you don’t lose them. One of the common reasons for system crash is that you forget to unregister hooks. When a module is removed, these hooks will still be triggered, but the module is no longer present in the kernel. That will cause system crash. To avoid this, make sure for each hook you add to your module, add a line in `removeFilter` to unregister it, so when the module is removed, those hooks are also removed.

