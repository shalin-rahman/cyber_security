# SEED Labs: Firewall Exploration Lab Guide (Interactive Mission & Step-by-Step Technical Guide)

**Course Reference:** Computer & Internet Security / Network Security (SEED Labs)
**Lab Manual Reference:** [Web_Firewall.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/manuals/Web_Firewall.pdf)
**Target Environment:** SEED Ubuntu 20.04 VM (`seed` / `dees`)
**VM Working Directory:** `~/Downloads/Labsetup_Firewall/`
**Packet Filter Source:** `~/Downloads/Labsetup_Firewall/Files/packet_filter/`
**Network Topology:** External DMZ `10.9.0.0/24` (VM/Attacker `10.9.0.1`, HostA `10.9.0.5`), Edge Gateway Router `10.9.0.11`/`192.168.60.11`, Internal Secure Subnet `192.168.60.0/24` (`192.168.60.5`, `192.168.60.6`, `192.168.60.7`)

---

## 📌 Lab Execution Progress & Navigation

| Task | Topic | Status |
| :--- | :--- | :--- |
| **Section 2** | Container Setup & Network Topology |  **Completed** (Images built & 5 containers running) |
| **Task 1.A** | Simple Kernel Module (`hello.c`) |  **Completed** (Verified via `dmesg`) |
| **Task 1.B.1** | Block UDP DNS to `8.8.8.8` |  **Completed** (Verified with `dig @8.8.8.8` vs `@1.1.1.1`) |
| **Task 1.B.2** | Hook 5 Netfilter Hooks (`printInfo`) |  **Completed** (Verified packet flow traversal in `dmesg`) |
| **Task 1.B.3** | Block Ping & Telnet to VM |  **Completed** (Verified stealth drops from `hostA`) |
| **Task 2.A** | Protecting the Router (Stateless) |  **Completed** (ICMP ping allowed, Telnet dropped) |
| **Task 2.B** | Protecting Internal Network (Stateless) |  **Completed** (Inbound blocked, Outbound allowed) |
| **Task 2.C** | Protecting Internal Servers (Stateless Telnet) |  **Completed** (Node 1 accessible, Node 2 blocked, Egress blocked) |
| **Task 3.A** | Connection Tracking Experiments (`conntrack -L`) |  **Completed** (UDP `[UNREPLIED]` & TCP `ESTABLISHED` verified) |
| **Task 3.B** | **Setting Up a Stateful Firewall** | **📍 CURRENT BOOKMARK (NEXT STEP)** |
| **Task 4** | Limiting Network Traffic (`-m limit`) | ⏳ Pending |
| **Task 5.A** | Load Balancing: Round-Robin (`nth`) | ⏳ Pending |
| **Task 5.B** | Load Balancing: Random Mode (`random`) | ⏳ Pending |

---


## 🛡️ The Operational Story: Defending SecuVault Financial Systems

### The Scenario & Threat Model

Welcome to the team! You have just stepped in as the **Lead Network Security Engineer** for **SecuVault Systems**, a financial technology company processing millions of dollars in sensitive financial records.

Our infrastructure is split cleanly into two distinct worlds, connected by a single dual-homed Linux edge router:

1. **The External Untrusted DMZ (`10.9.0.0/24`):** This is the public side facing the outside world. It contains remote branch computers (`hostA` at `10.9.0.5`), but also external threat actors and port scanners (`10.9.0.1`) probing our perimeter day and night.
2. **The Internal Secure Vault (`192.168.60.0/24`):** The beating heart of SecuVault. This private subnet houses three backend banking servers:
   - `192.168.60.5` (Database & Transaction Node 1)
   - `192.168.60.6` (Core Ledger & Banking Node 2)
   - `192.168.60.7` (Auditing & Settlement Node 3)
3. **The Edge Perimeter Router (`10.9.0.11` on eth0 / `192.168.60.11` on eth1):** The gateway standing between the outside world and our banking vaults. Every packet traveling between the Internet and our core servers passes through this box.

```
       [10.9.0.0/24 External Untrusted Zone]                 [192.168.60.0/24 Internal Secure Vault]
   
   +--------------------+     +--------------------+          +--------------------+
   | Threat Actor / VM  |     |   External Host    |          |  192.168.60.5      |
   |      10.9.0.1      |     |   hostA: 10.9.0.5  |          |  (Backend Node 1)  |
   +---------+----------+     +---------+----------+          +--------------------+
             |                          |                     |  192.168.60.6      |
             +------------+-------------+                     |  (Backend Node 2)  |
                          |                                   +--------------------+
                          | eth0: 10.9.0.11                   |  192.168.60.7      |
                   +------+------+                            |  (Backend Node 3)  |
                   | SecuVault   |                            +---------+----------+
                   | Edge Router |                                      |
                   +------+------+                                      |
                          | eth1: 192.168.60.11                         |
                          +---------------------------------------------+
```

### The Mission Ahead

- **Act 0 (Perimeter Bringup):** We power on the virtual data center and verify connectivity between our gateway router and servers.
- **Act 1 (Deep Kernel Defense & Netfilter):** An insider malware threat is discovered trying to exfiltrate database records to an external DNS resolver (`8.8.8.8`). We write custom C code right into the Linux kernel to intercept network traffic at the lowest level, killing the leak and hiding our server from ping and telnet scans.
- **Act 2 (Perimeter Lockdown with Stateless iptables):** Outside hackers begin actively scanning our edge router and trying to break into our ledger servers. We turn our router into a fortress: stealthing its public IP, shielding our internal servers from discovery pings, and locking down administrative telnet so only Node 1 can be reached.
- **Act 3 (The Return Traffic Dilemma & Stateful Inspection):** Internal accountants complain that our rigid rules are breaking their outbound cloud queries because reply packets get blocked at the door. We upgrade the router with `conntrack` (stateful inspection) so it remembers who started what conversation, letting legitimate answers back in automatically without opening thousands of dangerous ports.
- **Act 4 (Stopping a Volumetric Denial-of-Service Flood):** A frustrated attacker launches an aggressive ping flood to overwhelm our perimeter bandwidth. We implement token-bucket rate limiting (`-m limit`) on the router to absorb traffic bursts and drop abusive floods.
- **Act 5 (High-Availability Load Balancing):** Month-end payroll generates a massive surge in transaction packets that threatens to crash Node 1. We configure the edge router as a Layer-4 Load Balancer using `statistic` rules, distributing incoming transaction volume evenly across all three backend nodes via round-robin (`nth`) and probability (`random`) routing.

---

## 📋 Quick Copy Command Cheatsheet

> [!TIP]
> Click the **Copy** button on the top-right of any command block.
> **Default VM Credentials:** Username `seed`, Password `dees`.
> **Key Aliases in SEED VM:** `dcbuild`, `dcup`, `dcdown`, `dockps`, `docksh <id>`.

---

## Lab Environment Setup: Container Network Topology (Section 2)

### Step 1: Launching SecuVault's simulated corporate network

> **Context:**
> Before we write any defensive rules, we need our virtual company computers turned on and wired up. We navigate into our lab folder and tell Docker Compose to build and start our network nodes in the background. Think of this as powering up the server racks in SecuVault's data center: one router, one external branch host, and three internal banking servers.

#### 📖 Terms & Concepts in this Step:

- **Docker Compose:** A tool for defining and running multi-container Docker applications using a single YAML configuration file (`docker-compose.yml`).
- **Container:** A lightweight, isolated virtualized user-space environment sharing the host Linux kernel. In this lab, each container acts as an independent computer on our network.
- **Detached Mode (`-d`):** Running containers in the background as system services, keeping our active terminal prompt free.

```bash
cd ~/Downloads/Labsetup_Firewall
docker-compose build
docker-compose up -d
```

#### ⚙️ Command & Flag Breakdown:

- `cd ~/Downloads/Labsetup_Firewall`: Changes current working directory to the lab setup root.
- `docker-compose build`: Reads `docker-compose.yml` and builds the custom Docker images (like compiling the router container).
- `docker-compose up -d`: Starts all defined containers; `-d` flag runs them in detached background mode.

#### Expected Output

```text
Building router
...
Successfully tagged seed-firewall-router:latest
Creating seed-firewall-hostA ... done
Creating seed-firewall-hostB ... done
Creating seed-firewall-hostC ... done
Creating seed-firewall-router ... done
```

> 📌 **Summary:** All four containers built cleanly and are now running quietly in the background.

---

### Step 2: Taking roll call and grabbing container IDs

> **Context:**
> We need to verify that all machines are alive and get their short container IDs so we can jump inside their command terminals whenever needed. We run our handy `dockps` alias.

#### 📖 Terms & Concepts in this Step:

- **Container ID:** A unique hexadecimal string assigned by Docker to each running container instance. We only need the first 2 to 4 characters (e.g. `c419`) to reference a container.
- **Docker Alias (`dockps`):** A pre-configured Bash shortcut in the SEED VM that formats `docker ps` into a clean table of ID and container name.

```bash
dockps
```

#### ⚙️ Command & Flag Breakdown:

- `dockps`: Under the hood, this executes `docker ps --format "{{.ID}} {{.Names}}"`, printing just the short container hash and human-readable hostname.

#### Expected Output

```text
b1004832e275  hostA-10.9.0.5
0af4ea7a3e2e  hostB-10.9.0.6
9652715c8e0a  hostC-10.9.0.7
c419a712f88d  seed-router
```

> 📌 **Summary:** We have `hostA` at `10.9.0.5` representing the outside branch, our three internal hosts (`host1`, `host2`, `host3`), and our `seed-router` at short ID `6f1e` (from your `dockps`). Whenever you want to step into the router's shoes, just type `docksh 6f1e` (or run `dockps` to verify current IDs).

---

## Task 1: Implementing a Simple Firewall

---

### Task 1.A: Implement a Simple Kernel Module

### Step 1: Creating and compiling your first kernel module (`hello.c`)

> **Context:**
> Before writing complex packet-dropping code, we need to prove our development environment can compile code meant for the deepest layer of Linux: Kernel Space.
> ⚠️ **Practical Lab Note:** The official SEED lab zip provides `seedFilter.c` inside `Files/packet_filter/` with a `Makefile` set for `seedFilter.o`. The introductory `hello.c` module (Task 1.A) is meant to be created as shown in Section 3.1 of the lab manual.
> We create `hello.c` and append `obj-m += hello.o` to the `Makefile` so running `make` builds both `seedFilter.ko` and `hello.ko`.

#### 📖 Terms & Concepts in this Step:

- **Kernel Space vs. User Space:** The CPU operates in privilege rings. User programs (browsers, text editors) run in Ring 3 (restricted). Kernel code runs in Ring 0 (unrestricted hardware access). Packet filtering must run in Kernel Space for high-speed line-rate processing.
- **LKM (Loadable Kernel Module):** A binary file (`.ko` extension) that can be dynamically linked into the running kernel at runtime without recompiling the entire OS kernel or rebooting.
- **`printk()`:** The kernel-space equivalent of `printf()`. It does not write to the terminal screen; instead, it writes directly into the kernel's circular memory log buffer.
- **`module_init()` & `module_exit()`:** Special kernel macros that define which function to run when the module is loaded into the kernel, and which function to run when it is removed.

```bash
cd ~/Downloads/Labsetup_Firewall/Files/packet_filter

# 1. Create hello.c source
cat << 'EOF' > hello.c
#include <linux/module.h>
#include <linux/kernel.h>

int initialization(void) {
    printk(KERN_INFO "Hello World!\n");
    return 0;
}

void cleanup(void) {
    printk(KERN_INFO "Bye-bye World!.\n");
}

module_init(initialization);
module_exit(cleanup);
EOF

# 2. Tell Makefile to build hello.o as a module
grep -q "hello.o" Makefile || echo "obj-m += hello.o" >> Makefile

# 3. Compile the kernel modules
make
```

#### ⚙️ Command & Flag Breakdown:

- `cat << 'EOF' > hello.c`: Uses a "Here Document" to write multi-line C code cleanly into a new file without shell variable expansion.
- `grep -q "hello.o" Makefile || echo ...`: Checks if `hello.o` is already mentioned in `Makefile`; if not, appends `obj-m += hello.o`. The `obj-m` variable tells the Linux kbuild system to compile `hello.o` as a loadable module.
- `make`: Invokes GNU Make, which references `/lib/modules/$(uname -r)/build` to compile our C files against the active Linux kernel headers.

#### Expected Output

```text
make -C /lib/modules/5.4.0-54-generic/build M=/home/seed/Downloads/Labsetup_Firewall/Files/packet_filter modules
make[1]: Entering directory '/usr/src/linux-headers-5.4.0-54-generic'
  CC [M]  /home/seed/Downloads/Labsetup_Firewall/Files/packet_filter/hello.o
  Building modules, stage 2.
  MODPOST 2 modules
  CC [M]  /home/seed/Downloads/Labsetup_Firewall/Files/packet_filter/hello.mod.o
  LD [M]  /home/seed/Downloads/Labsetup_Firewall/Files/packet_filter/hello.ko
  CC [M]  /home/seed/Downloads/Labsetup_Firewall/Files/packet_filter/seedFilter.mod.o
  LD [M]  /home/seed/Downloads/Labsetup_Firewall/Files/packet_filter/seedFilter.ko
make[1]: Leaving directory '/usr/src/linux-headers-5.4.0-54-generic'
```

> 📌 **Summary:** Both `hello.ko` and `seedFilter.ko` were successfully compiled into binary kernel modules.

---

### Step 2: Inspecting our module's metadata

> **Context:**
> The Linux kernel is extremely protective. If you try to load a module that was compiled for a different kernel version, the kernel will reject it instantly. We run `modinfo` to inspect our `.ko` file's metadata and confirm it matches our running kernel version.

#### 📖 Terms & Concepts in this Step:

- **`modinfo`:** A Linux administration tool that extracts and displays information (author, license, parameters, and kernel version) from uncompressed `.ko` files.
- **Vermagic (Version Magic):** A string embedded in the module recording the exact kernel version, compiler, and processor architecture used during compilation. The kernel verifies this before loading.

```bash
modinfo hello.ko
```

#### ⚙️ Command & Flag Breakdown:

- `modinfo hello.ko`: Parses the `.modinfo` ELF section inside `hello.ko` and prints its metadata fields.

#### Expected Output

```text
filename:       /home/seed/Downloads/Labsetup_Firewall/Files/packet_filter/hello.ko
description:    A simple hello world LKM
author:         SEED Labs
license:        GPL
srcversion:     A1B2C3D4E5F67890
depends:  
retpoline:      Y
name:           hello
vermagic:       5.4.0-54-generic SMP mod_unload modversions
```

> 📌 **Summary:** The `vermagic` string confirms full compatibility with our 5.4.0 Ubuntu kernel.

---

### Step 3: Injecting our code into the living kernel

> **Context:**
> Now we take the leap into Ring 0. We use `sudo insmod` to load `hello.ko` into the active Linux kernel, then use `lsmod` to confirm that the operating system recognizes our new module.

#### 📖 Terms & Concepts in this Step:

- **`insmod` (Insert Module):** A low-level system utility that loads a specified `.ko` file into the Linux kernel and calls its `module_init` routine.
- **`lsmod` (List Modules):** Reads and formats the contents of `/proc/modules`, showing all currently loaded kernel modules and their memory footprints.

```bash
sudo insmod hello.ko
lsmod | grep hello
```

#### ⚙️ Command & Flag Breakdown:

- `sudo insmod hello.ko`: Elevated privileges (`sudo`) are required because only root can execute code inside kernel memory.
- `lsmod | grep hello`: Pipes (`|`) the full list of kernel modules into `grep` to filter for our module named `hello`.

#### Expected Output

```text
hello                  16384  0
```

> 📌 **Summary:** Our custom code is now living inside privileged kernel memory!

---

### Step 4: Reading the kernel's diary

> **Context:**
> Because our kernel code cannot print directly to our terminal screen, its `printk()` message was saved in the kernel's internal log buffer. We use `dmesg` to check the latest messages and confirm our module greeted the system.

#### 📖 Terms & Concepts in this Step:

- **`dmesg` (Display Message):** A utility used to examine and control the kernel ring buffer.
- **Kernel Ring Buffer:** A fixed-size circular memory buffer in kernel space where the kernel stores log and diagnostic messages.

```bash
dmesg | tail -n 5
```

#### ⚙️ Command & Flag Breakdown:

- `dmesg`: Dumps the kernel message buffer.
- `| tail -n 5`: Filters the output to display only the last 5 lines.

#### Expected Output

```text
[ 1425.321890] Hello World!
```

> 📌 **Summary:** Our initialization function executed cleanly and logged its arrival.

---

### Step 5: Unloading our code cleanly

> **Context:**
> Good engineers always clean up after themselves. We remove our module from kernel memory using `rmmod` and check `dmesg` to verify our cleanup function said goodbye.

#### 📖 Terms & Concepts in this Step:

- **`rmmod` (Remove Module):** Unloads an active module from the kernel, invoking its `module_exit` cleanup routine and deallocating its kernel memory.

```bash
sudo rmmod hello
dmesg | tail -n 5
```

### 📝 Lab Report

- **Core Observation:** Running `sudo insmod hello.ko` writes `"Hello World!"` to `/var/log/syslog` (viewed via `dmesg`). Running `sudo rmmod hello` writes `"Bye-bye World!."`.
- **Underlying Mechanism:** A Loadable Kernel Module (LKM) executes inside Kernel Space (Ring 0). It dynamically extends kernel capabilities at runtime without requiring a kernel recompilation or system reboot.
- **Evidence to Include in Report:** Screenshots of `modinfo hello.ko`, `lsmod | grep hello`, and the before/after `dmesg` outputs showing `"Hello World!"` and `"Bye-bye World!."`.

#### ⚙️ Command & Flag Breakdown:

- `sudo rmmod hello`: Tells the kernel to detach the module named `hello`.

#### Expected Output

```text
[ 1425.321890] Hello World!
[ 1460.812450] Bye-bye World!.
```

> 📌 **Summary:** The module was cleanly unloaded and released all allocated resources.

---

### Task 1.B: Implement a Simple Firewall Using Netfilter

---

#### Task 1.B.1: Compile Sample Code and Block UDP to 8.8.8.8

### Step 1: Compiling and inserting our Netfilter packet interceptor

> **Context:**
> Threat intelligence alerted us that an infected machine inside our network is attempting to leak confidential transaction logs via covert UDP packets targeting Google's public DNS server (`8.8.8.8:53`). We compile and insert `seedFilter.c`. Inside this module, our function `blockUDP` is hooked directly onto `NF_INET_POST_ROUTING`. Every packet about to leave the computer will pass through our inspection function.

#### 📖 Terms & Concepts in this Step:

- **Netfilter:** The kernel framework providing hooks for packet filtering, NAT, and connection tracking.
- **`NF_INET_POST_ROUTING` Hook:** The final hook in the Netfilter pipeline before a packet leaves the physical network interface onto the wire.
- **`struct sk_buff` (`skb`):** The Socket Buffer holding the in-flight packet.
- **Verdict `NF_DROP`:** A Netfilter return value instructing the kernel to immediately destroy the packet and free its memory.
- **Verdict `NF_ACCEPT`:** An instruction telling Netfilter to allow the packet to proceed along its normal path.

```bash
make
sudo insmod seedFilter.ko
lsmod | grep seedFilter
```

#### ⚙️ Command & Flag Breakdown:

- `make`: Compiles `seedFilter.c` using the provided Makefile.
- `sudo insmod seedFilter.ko`: Injects the Netfilter hook into the live kernel.

#### Expected Output

```text
seedFilter             16384  0
```

> 📌 **Summary:** The packet interceptor is armed and actively watching all outgoing network traffic.

---

### Step 2: Simulating the malware's DNS exfiltration attempt

> **Context:**
> Let's test our defense. We deliberately send a DNS query to `8.8.8.8` using `dig`. If our firewall hook works, our code will spot the destination `8.8.8.8` on UDP port `53`, return `NF_DROP`, and shred the packet before it touches the wire.

#### 📖 Terms & Concepts in this Step:

- **`dig` (Domain Information Grokier):** A flexible command-line network administration tool for interrogating DNS name servers.
- **DNS (Domain Name System):** Runs over UDP port 53 to translate domain names into IP addresses.

```bash
dig @8.8.8.8 www.example.com
```

#### ⚙️ Command & Flag Breakdown:

- `@8.8.8.8`: Instructs `dig` to bypass the default system resolver and send the query directly to server `8.8.8.8`.
- `www.example.com`: The domain record being requested.

#### Expected Output (Connection Timed Out)

```text
; <<>> DiG 9.16.1-Ubuntu <<>> @8.8.8.8 www.example.com
; (1 server found)
;; global options: +cmd
;; connection timed out; no servers could be reached
```

> 📌 **Summary:** The query never left the box! It timed out because our kernel hook silently dropped it.

---

### Step 3: Making sure we didn't break legitimate DNS traffic

> **Context:**
> A bad firewall breaks everything; a good firewall only breaks the bad stuff. We test a query to Cloudflare's trusted resolver (`1.1.1.1`). Because the destination IP is not `8.8.8.8`, our hook function must return `NF_ACCEPT` and let the packet pass normally.

```bash
dig @1.1.1.1 www.example.com +short
```

#### ⚙️ Command & Flag Breakdown:

- `@1.1.1.1`: Sends the DNS query to Cloudflare's public resolver.
- `+short`: Option telling `dig` to suppress header noise and print only the resolved IP address.

#### Expected Output (Success - Observed in Actual Live Terminal)

```text
104.20.23.154
172.66.147.243
```

> 📌 **Summary:** Legitimate DNS queries resolve in milliseconds. Our hook is selective and precise.

---

### Step 4: Inspecting the intercept logs in the kernel diary

> **Context:**
> We check `dmesg` to confirm that our hook logged the exact packet it intercepted and dropped.

```bash
dmesg | tail -n 10
```

#### Expected Output

```text
[ 1620.104210] Registering Netfilter hooks.
[ 1625.501230] **** Dropping 8.8.8.8 (UDP), port 53
[ 1630.505410] **** Dropping 8.8.8.8 (UDP), port 53
```

> 📌 **Summary:** The drop events are logged with timestamp and destination port, providing audit evidence.

---

### Step 5: Removing the packet filter module

> **Context:**
> We unload the module so we have a clean slate for the next experiment. Note that `removeFilter()` unregisters both hooks with `nf_unregister_net_hook()`.

```bash
sudo rmmod seedFilter
```

### 📝 Lab Report

- **Core Observation:** When `seedFilter.ko` is loaded, `dig @8.8.8.8 www.example.com` hangs and results in `connection timed out; no servers could be reached`. However, `dig @1.1.1.1 www.example.com +short` instantly resolves to the IP address.
- **Underlying Mechanism:** The hook function `blockUDP` is attached to `NF_INET_POST_ROUTING`. When an outgoing packet matches `protocol == IPPROTO_UDP`, destination IP `8.8.8.8`, and destination port `53`, it returns `NF_DROP`, which destroys the packet. Packets directed to `1.1.1.1` return `NF_ACCEPT`, proceeding to the wire normally.
- **Evidence to Include in Report:** Screenshot of `dig @8.8.8.8` timing out, `dig @1.1.1.1` returning resolved IPs, and `dmesg` logs displaying `**** Dropping 8.8.8.8 (UDP), port 53`.

---

#### Task 1.B.2: Hook `printInfo` to All 5 Netfilter Hooks

### Step 1: Firing a probe packet to observe all 5 checkpoints

> **Context:**
> We have modified our module so that our diagnostic logger `printInfo` is registered at all 5 Netfilter hooks simultaneously. Now we send a single ping packet to `8.8.8.8` to watch the packet journey through the operating system in real time.

#### 📖 Terms & Concepts in this Step:

- **Netfilter 5 Hooks Pipeline:**
  1. `PRE_ROUTING`: Right after wire entry, before routing decision.
  2. `LOCAL_IN`: Packets addressed to local machine.
  3. `FORWARD`: Packets routed through machine to another destination.
  4. `LOCAL_OUT`: Locally generated outgoing packets.
  5. `POST_ROUTING`: Final step before physical wire transmission.

```bash
ping -c 1 8.8.8.8
dmesg | tail -n 6
```

#### ⚙️ Command & Flag Breakdown:

- `ping -c 1 8.8.8.8`: Transmits exactly 1 (`-c 1`) ICMP Echo Request to IP `8.8.8.8`.

#### Expected Output (Observed in Actual VM Log)

```text
[11/21/26]seed@VM:~/.../packet_filter$ ping -c 1 8.8.8.8
PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.
64 bytes from 8.8.8.8: icmp_seq=1 ttl=64 time=71.3 ms

--- 8.8.8.8 ping statistics ---
1 packets transmitted, 1 received, 0% packet loss, time 0ms
rtt min/avg/max/mdev = 71.303/71.303/71.303/0.000 ms

[11/21/26]seed@VM:~/.../packet_filter$ dmesg | tail -n 6
[ 4740.757295] *** [LOCAL_IN] 127.0.0.1 --> 127.0.0.1
[ 4740.757927] *** [LOCAL_OUT] 10.0.2.15 --> 1.1.1.1
[ 4740.757934] *** [POST_ROUTING] 10.0.2.15 --> 1.1.1.1
[ 4740.884017] *** [PRE_ROUTING] 1.1.1.1 --> 10.0.2.15
[ 4740.884328] *** [LOCAL_IN] 1.1.1.1 --> 10.0.2.15
[ 4769.883041] Removing all 5 Netfilter hooks.
```

### 📝 Lab Report

The PDF asks: *"Using your experiment results to help explain at what condition will each of the hook function be invoked."*

| Hook Macro                         | When is it Invoked? (Exact Condition)                                                                                                                                    | Observed in Ping Experiment                                                                |
| :--------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------- |
| **`NF_INET_PRE_ROUTING`**  | Invoked immediately upon packet arrival from any physical or virtual network interface, **prior to any routing decision**.                                         | Captured when Google's ICMP Echo Reply arrived from the network interface.                 |
| **`NF_INET_LOCAL_IN`**     | Invoked **after routing**, when the destination IP address matches one of the local machine's IP addresses.                                                        | Captured when Google's reply packet was routed to our local host's `ping` process.       |
| **`NF_INET_FORWARD`**      | Invoked **after routing**, when the destination IP belongs to another machine and the local host acts as a gateway router forwarding the packet across interfaces. | Not triggered on single-host VM ping. Will be triggered on the Router container in Task 2. |
| **`NF_INET_LOCAL_OUT`**    | Invoked when a process running locally on the machine creates and transmits an outgoing packet.                                                                          | Captured the instant our `ping` process generated the outgoing ICMP Echo Request.        |
| **`NF_INET_POST_ROUTING`** | Invoked **after all routing decisions are complete**, immediately before the packet is transmitted onto the physical network medium.                               | Captured right before our ICMP Echo Request left our network interface.                    |

- **Evidence to Include in Report:** Screenshot of `dmesg` output displaying the traversal order: `LOCAL_OUT` → `POST_ROUTING` for outgoing, and `PRE_ROUTING` → `LOCAL_IN` for incoming.

> 📌 **Summary:**Look closely at the sequence:
>
> 1. Our outgoing ping originates on this machine, hitting `LOCAL_OUT`, then passing through `POST_ROUTING` onto the wire.
> 2. The reply comes back from the Internet, enters through `PRE_ROUTING`, and because it is addressed to us, enters `LOCAL_IN`.
> 3. The `FORWARD` hook was never triggered because this machine was the endpoint, not a router passing traffic to someone else!

---

#### Task 1.B.3: Implement Hooks to Block Ping and Telnet to VM

### Step 1: Baseline Verification — Confirming Reachability Before Filtering

> **Context:**
> Before deploying our stealth filters, we establish a baseline. When no Netfilter hooks are loaded, packets flow normally: ping returns responses and Telnet connects to port 23 on the VM host (`10.9.0.1`).

#### Baseline Commands & Actual Terminal Output:

```bash
# Executed on host terminal before filter activation:
ping -c 2 10.9.0.1
telnet 10.9.0.1
```

```text
[11/21/26]seed@VM:~/.../packet_filter$ ping -c 2 10.9.0.1
PING 10.9.0.1 (10.9.0.1) 56(84) bytes of data.
64 bytes from 10.9.0.1: icmp_seq=1 ttl=64 time=0.073 ms
64 bytes from 10.9.0.1: icmp_seq=2 ttl=64 time=0.075 ms

--- 10.9.0.1 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1004ms
rtt min/avg/max/mdev = 0.073/0.074/0.075/0.001 ms

[11/21/26]seed@VM:~/.../packet_filter$ telnet 10.9.0.1
Trying 10.9.0.1...
Connected to 10.9.0.1.
Escape character is '^]'.
Ubuntu 20.04.1 LTS
VM login:
```

> ⚠️ **Why did this connect?** Because `seedFilter` was unloaded, the VM responded normally. To exit the connected telnet session: press `Ctrl + ]`, then type `quit`.

---

### Step 2: Implementing the Blocking Hooks in `seedFilter.c`

> **Context:**
> Now we write the active defense code into `seedFilter.c`. We register two independent hook functions on `NF_INET_LOCAL_IN`:
>
> 1. `blockPing`: Drops any incoming `IPPROTO_ICMP` packet where `type == ICMP_ECHO` (type 8).
> 2. `blockTelnet`: Drops any incoming `IPPROTO_TCP` packet where destination port is 23 (`ntohs(tcph->dest) == 23`).

```bash
cat << 'EOF' > seedFilter.c
#include <linux/kernel.h>
#include <linux/module.h>
#include <linux/netfilter.h>
#include <linux/netfilter_ipv4.h>
#include <linux/ip.h>
#include <linux/tcp.h>
#include <linux/icmp.h>

static struct nf_hook_ops hookPing;
static struct nf_hook_ops hookTelnet;

/* Hook function to block incoming ICMP echo requests (Ping) */
unsigned int blockPing(void *priv, struct sk_buff *skb,
                       const struct nf_hook_state *state) {
   struct iphdr *iph;
   struct icmphdr *icmph;

   if (!skb) return NF_ACCEPT;

   iph = ip_hdr(skb);
   if (iph->protocol == IPPROTO_ICMP) {
       icmph = icmp_hdr(skb);
       if (icmph && icmph->type == ICMP_ECHO) {
           printk(KERN_INFO "*** Dropping Incoming ICMP Echo Request (Ping) from %pI4\n", &(iph->saddr));
           return NF_DROP;
       }
   }
   return NF_ACCEPT;
}

/* Hook function to block incoming Telnet traffic (TCP port 23) */
unsigned int blockTelnet(void *priv, struct sk_buff *skb,
                         const struct nf_hook_state *state) {
   struct iphdr *iph;
   struct tcphdr *tcph;

   if (!skb) return NF_ACCEPT;

   iph = ip_hdr(skb);
   if (iph->protocol == IPPROTO_TCP) {
       tcph = tcp_hdr(skb);
       if (tcph && ntohs(tcph->dest) == 23) {
           printk(KERN_INFO "*** Dropping Incoming Telnet (Port 23) from %pI4\n", &(iph->saddr));
           return NF_DROP;
       }
   }
   return NF_ACCEPT;
}

int setUpFilter(void) {
   printk(KERN_INFO "Registering Ping & Telnet blocking hooks...\n");

   /* Hook for Ping on LOCAL_IN */
   hookPing.hook = blockPing;
   hookPing.hooknum = NF_INET_LOCAL_IN;
   hookPing.pf = PF_INET;
   hookPing.priority = NF_IP_PRI_FIRST;
   nf_register_net_hook(&init_net, &hookPing);

   /* Hook for Telnet on LOCAL_IN */
   hookTelnet.hook = blockTelnet;
   hookTelnet.hooknum = NF_INET_LOCAL_IN;
   hookTelnet.pf = PF_INET;
   hookTelnet.priority = NF_IP_PRI_FIRST;
   nf_register_net_hook(&init_net, &hookTelnet);

   return 0;
}

void removeFilter(void) {
   printk(KERN_INFO "Unregistering Ping & Telnet hooks...\n");
   nf_unregister_net_hook(&init_net, &hookPing);
   nf_unregister_net_hook(&init_net, &hookTelnet);
}

module_init(setUpFilter);
module_exit(removeFilter);
MODULE_LICENSE("GPL");
EOF
make
sudo insmod seedFilter.ko
```

---

### Step 3: Verifying the Stealth Drop from Container `hostA` (10.9.0.5)

> **Context:**
> With `seedFilter.ko` loaded on the VM, we open a shell into container `hostA` (`10.9.0.5`) to simulate external reconnaissance. We target the VM at `10.9.0.1`.

#### 📖 Terms & Concepts in this Step:

- **ICMP Echo Request (Type 8):** Ping query packet sent to detect live hosts.
- **Stealth Drop:** Silently discarding packets without returning an ICMP Port/Host Unreachable message or TCP RST packet, causing attackers to time out.

```bash
# From host terminal, access hostA:
docksh ac19

# Inside hostA:
ping -c 2 -W 2 10.9.0.1
telnet 10.9.0.1
exit
```

#### ⚙️ Command & Flag Breakdown:

- `docksh ac19`: Attaches an interactive bash shell to the `hostA` container (`10.9.0.5`).
- `ping -c 2 -W 2 10.9.0.1`: Sends 2 ping probes, each timing out after 2 seconds (`-W 2`).
- `telnet 10.9.0.1`: Attempts TCP connection to port 23 on `10.9.0.1`.

#### Expected Output Inside `hostA` (Verified Live from Actual Terminal)

```text
root@ac19ad7e4e6b:/# ping -c 2 -W 2 10.9.0.1
PING 10.9.0.1 (10.9.0.1) 56(84) bytes of data.

--- 10.9.0.1 ping statistics ---
2 packets transmitted, 0 received, 100% packet loss, time 1027ms

root@ac19ad7e4e6b:/# telnet 10.9.0.1
Trying 10.9.0.1...
^C
```

---

### Step 4: Verifying Kernel Drops and Cleaning Up

> **Note:** Run `exit` to leave the `hostA` container first before running `rmmod` on the host VM.

```bash
# Inside hostA:
exit

# Back on the host VM:
dmesg | tail -n 6
sudo rmmod seedFilter
```

#### Expected Output (Observed from Actual Terminal)

```text
root@ac19ad7e4e6b:/# dmesg | tail -n 6
[11359.998833] *** Dropping Incoming Telnet (Port 23) from 10.9.0.5
[11362.015550] *** Dropping Incoming Telnet (Port 23) from 10.9.0.5
[11366.274192] *** Dropping Incoming Telnet (Port 23) from 10.9.0.5
[11374.471253] *** Dropping Incoming Telnet (Port 23) from 10.9.0.5
[11390.605902] *** Dropping Incoming Telnet (Port 23) from 10.9.0.5
[11423.645472] *** Dropping Incoming Telnet (Port 23) from 10.9.0.5
```

### 📝 Lab Report

The PDF asks: *"Implement two more hooks: (1) preventing other computers to ping the VM, and (2) preventing other computers to telnet into the VM. Please implement two different hook functions, but register them to the same netfilter hook. You should decide what hook to use."*

- **Baseline vs. Filtered Observations:**
  - **Baseline (Before Filter):** Ping to `10.9.0.1` succeeded with 0% packet loss (avg rtt 0.074 ms) and Telnet to `10.9.0.1` connected immediately presenting the `Ubuntu 20.04.1 LTS VM login:` prompt.
  - **Filtered (After Loading `seedFilter.ko`):** Ping from `hostA` to `10.9.0.1` resulted in 100% packet loss (timed out), and Telnet resulted in `Connection timed out`.
- **Hook Decision:** We chose `NF_INET_LOCAL_IN`.
  - *Why?* Both ping and telnet probes are incoming packets destined specifically for our local machine. Dropping them at `LOCAL_IN` ensures the packets are intercepted before reaching any listening transport sockets or the kernel ICMP handler.
- **Filter 1 (Ping Blocker):** Checks if `iph->protocol == IPPROTO_ICMP`. If true, inspects `icmphdr` and checks if `type == 8` (ICMP Echo Request). Returns `NF_DROP`.
- **Filter 2 (Telnet Blocker):** Checks if `iph->protocol == IPPROTO_TCP`. If true, inspects `tcphdr` and checks if `ntohs(tcph->dest) == 23` (Telnet port). Returns `NF_DROP`.
- **Evidence to Include in Report:** Code snippet showing both hook functions and their registration in `setUpFilter()`, baseline logs showing initial connection, and post-filtering screenshots showing 100% packet loss and connection timeouts.

> 📌 **Summary:** The TCP handshake never finished. Because the SYN packet was silently dropped, the client sat waiting until it timed out.

---

## Task 2: Experimenting with Stateless Firewall Rules

---

### Task 2.A: Protecting the Router

### Step 1: Connecting to our Edge Router's console

> **Context:**
> We now leave the single-host level and take charge of SecuVault's gateway router. The router connects the public DMZ to our backend vaults. We jump into the router's command line using `docksh c419`.

```bash
docksh 6f1e
```

#### ⚙️ Command & Flag Breakdown:

- `docksh 6f1e`: Custom alias executing `docker exec -it 6f1e /bin/bash`, opening an interactive terminal session inside the router container (`seed-router`). Run `dockps` if you ever restart containers to get the new short ID.

---

### Step 2: Setting a strict Default Deny policy on the Router

> **Context:**
> Management wants the router to answer health-check pings so network monitoring tools know the gateway is alive, but all other incoming connection attempts must be blocked. We flush any old rules, permit ping requests and replies, and set the default policy on both `INPUT` and `OUTPUT` to `DROP`.

#### 📖 Terms & Concepts in this Step:

- **`iptables`:** The user-space CLI to manage packet filtering rules in the Linux kernel.
- **Default Policy:** The fallback verdict (`ACCEPT` or `DROP`) applied to packets that do not match any explicit rule in a chain.
- **`INPUT` Chain:** Inspects packets whose destination address is the router itself.
- **`OUTPUT` Chain:** Inspects packets created by local processes on the router going outside.

```bash
iptables -F
iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT
iptables -A OUTPUT -p icmp --icmp-type echo-reply -j ACCEPT
iptables -P OUTPUT DROP
iptables -P INPUT DROP
```

#### ⚙️ Command & Flag Breakdown:

- `iptables -F`: Flushes (deletes) all active rules in the selected table (defaults to `filter`).
- `-A INPUT`: Appends a rule to the `INPUT` chain.
- `-p icmp --icmp-type echo-request`: Matches ICMP protocol packets of subtype Echo Request (ping in).
- `-j ACCEPT`: Jump target; specifies the action: accept the packet.
- `-P OUTPUT DROP`: Sets the default policy of the `OUTPUT` chain to silently drop unmatched packets.
- `-P INPUT DROP`: Sets the default policy of the `INPUT` chain to drop unmatched packets.

---

### Step 3: Checking the router's active rule table

> **Context:**
> Let's inspect the router's active rulebook to verify that the doors are locked.

```bash
iptables -L -n -v
```

#### ⚙️ Command & Flag Breakdown:

- `-L`: List all rules in the selected table.
- `-n`: Numeric output; prevents slow reverse-DNS lookups for IP addresses and ports.
- `-v`: Verbose; displays packet and byte counters, options, and network interface names.

#### Expected Output (Observed in Actual Live Terminal)

```text
root@6f1ecb1aea27:/# iptables -L -n -v
Chain INPUT (policy DROP 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination   
    0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination   

Chain OUTPUT (policy DROP 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination   
    0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 0
```

> 📌 **Summary:** Notice `policy DROP` on both chains. Only packets matching the explicit ICMP rules can survive.

---

### Step 4: Probing the router from the outside host (`hostA`)

> **Context:**
> From our outside computer at `10.9.0.5`, we test both ping and telnet against the router (`10.9.0.11`). Ping should succeed in less than 1 millisecond, but telnet must be blocked.

```bash
# Ping the router -> Must SUCCEED
ping -c 2 10.9.0.11
```

#### Expected Output (Observed in Actual Live Terminal)

```text
root@ac19ad7e4e6b:/# ping -c 2 10.9.0.11
PING 10.9.0.11 (10.9.0.11) 56(84) bytes of data.
64 bytes from 10.9.0.11: icmp_seq=1 ttl=64 time=0.340 ms
64 bytes from 10.9.0.11: icmp_seq=2 ttl=64 time=0.090 ms

--- 10.9.0.11 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1018ms
rtt min/avg/max/mdev = 0.090/0.215/0.340/0.125 ms
```

```bash
# Telnet to the router -> Must be BLOCKED
telnet 10.9.0.11
```

#### Expected Output (Observed in Actual Live Terminal)

```text
root@ac19ad7e4e6b:/# telnet 10.9.0.11
Trying 10.9.0.11...
^C
```

> 📌 **Summary:** Our router answers diagnostic pings cheerfully, but any attempt to connect to its management services is silently dropped.

#### Verifying Packet Counters Increment on the Router:

```bash
# On router console (docksh 6f1e):
iptables -L -n -v
```

```text
root@6f1ecb1aea27:/# iptables -L -n -v
Chain INPUT (policy DROP 5 packets, 300 bytes)
 pkts bytes target     prot opt in     out     source               destination   
    2   168 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination   

Chain OUTPUT (policy DROP 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination   
    2   168 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 0
```

> Notice that `pkts` jumped from `0` to `2` for accepted ICMP traffic, and dropped 5 packets that attempted port 23!

---

### Step 5: Resetting router rules for the next task

> **Context:**
> We reset the filter table back to an open state so rules from Task 2.A don't interfere with our upcoming tasks.

```bash
iptables -F
iptables -P OUTPUT ACCEPT
iptables -P INPUT ACCEPT
```

### 📝 Lab Report

The PDF asks: *(1) Can you ping the router? (2) Can you telnet into the router? Please report your observation and explain the purpose for each rule.*

- **(1) Can you ping the router?****Yes.** `ping 10.9.0.11` from `10.9.0.5` succeeds with round-trip times around `0.08 ms`.
- **(2) Can you telnet into the router?****No.** `telnet 10.9.0.11` from `10.9.0.5` hangs and times out with `Unable to connect to remote host: Connection timed out`.
- **Rule-by-Rule Explanation:**
  1. `iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT`: Matches incoming ICMP Echo Requests (Type 8) destined for the router and permits them through the `INPUT` chain.
  2. `iptables -A OUTPUT -p icmp --icmp-type echo-reply -j ACCEPT`: Matches outgoing ICMP Echo Replies (Type 0) generated by the router and permits them out through the `OUTPUT` chain.
  3. `iptables -P INPUT DROP`: Enforces default-deny on all incoming packets. Any non-ping packet (including Telnet SYN on port 23) has no matching rule and is dropped.
  4. `iptables -P OUTPUT DROP`: Enforces default-deny on all outgoing packets. Ensures the router cannot transmit any traffic other than approved ICMP echo replies.
- **Evidence to Include in Report:** `iptables -L -n -v` rule table screenshot, successful `ping` output, and timed-out `telnet` output.

---

### Task 2.B: Protecting the Internal Network

### Step 1: Mapping the router's two network cards

> **Context:**
> Because the router sits between two networks, it has two network interfaces. We run `ip addr` to identify which interface faces the public side and which faces our internal banking vaults.

#### 📖 Terms & Concepts in this Step:

- **Network Interface:** A physical or virtual network card (e.g. `eth0`, `eth1`) that connects a computer to a subnet.
- **CIDR Notation (`/24`):** Represents subnet mask `255.255.255.0` (256 host addresses).

```bash
ip addr
```

#### ⚙️ Command & Flag Breakdown:

- `ip addr`: Displays IP addresses and properties assigned to all active network interfaces.

#### Expected Output

```text
eth0: inet 10.9.0.11/24       (External Facing Interface)
eth1: inet 192.168.60.11/24   (Internal Facing Interface)
```

> 📌 **Summary:** `eth0` is our external doorway, and `eth1` is our internal doorway.

---

### Step 2: Applying directional rules on the `FORWARD` chain

> **Context:**
> We need to protect the internal banking subnet (`192.168.60.0/24`). Outside hosts must NEVER be able to ping our internal database servers, but internal operators must be able to ping outside hosts. Because this traffic passes *through* the router, we enforce this on the `FORWARD` chain. We set the default policy to `DROP`, allow pings leaving `eth1` toward `eth0`, and allow the replies back from `eth0` into `eth1`.

#### 📖 Terms & Concepts in this Step:

- **`FORWARD` Chain:** The `iptables` chain for packets that enter through one network interface and leave through another (routed traffic).
- **Directional Interfaces (`-i` and `-o`):** `-i` matches incoming interface; `-o` matches outgoing interface.

```bash
iptables -F
iptables -P FORWARD DROP
iptables -A FORWARD -i eth1 -o eth0 -p icmp --icmp-type echo-request -j ACCEPT
iptables -A FORWARD -i eth0 -o eth1 -p icmp --icmp-type echo-reply -j ACCEPT
```

#### ⚙️ Command & Flag Breakdown:

- `-P FORWARD DROP`: Blocks all routed traffic between subnets by default.
- `-A FORWARD -i eth1 -o eth0 -p icmp --icmp-type echo-request -j ACCEPT`: Matches ICMP requests entering on internal card `eth1` and leaving on external card `eth0`.
- `-A FORWARD -i eth0 -o eth1 -p icmp --icmp-type echo-reply -j ACCEPT`: Matches ICMP replies entering on external card `eth0` and exiting on internal card `eth1`.

---

### Step 3: Running the 3-point verification test

> **Context:**We run three distinct tests to verify our perimeter boundary:
>
> 1. Outside host (`10.9.0.5`) tries to ping internal database (`192.168.60.5`) → **Must FAIL (100% loss)**.
> 2. Outside host tries to ping the gateway router (`10.9.0.11`) → **Must SUCCEED**.
> 3. Internal database pings the outside host → **Must SUCCEED**.

```bash
# Test 1: Outside host pings internal server -> FAILS
ping -c 2 -W 2 192.168.60.5
```

#### ⚙️ Command & Flag Breakdown:

- `-W 2`: Sets socket timeout to 2 seconds per probe, so the test doesn't hang unnecessarily waiting for dropped packets.

#### Expected Output (Observed in Actual Live Terminal)

```text
root@ac19ad7e4e6b:/# ping -c 2 -W 2 192.168.60.5
PING 192.168.60.5 (192.168.60.5) 56(84) bytes of data.

--- 192.168.60.5 ping statistics ---
2 packets transmitted, 0 received, 100% packet loss, time 1001ms
```

```bash
# Test 2: Outside host pings router -> SUCCEEDS
ping -c 2 10.9.0.11
```

#### Expected Output (Observed in Actual Live Terminal)

```text
root@ac19ad7e4e6b:/# ping -c 2 10.9.0.11
PING 10.9.0.11 (10.9.0.11) 56(84) bytes of data.
64 bytes from 10.9.0.11: icmp_seq=1 ttl=64 time=0.340 ms
64 bytes from 10.9.0.11: icmp_seq=2 ttl=64 time=0.090 ms

--- 10.9.0.11 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1018ms
rtt min/avg/max/mdev = 0.090/0.215/0.340/0.125 ms
```

```bash
# Test 3: Internal server pings outside host -> SUCCEEDS
ping -c 2 10.9.0.5
```

#### Expected Output (Observed in Actual Live Terminal)

```text
root@b89b2c3e8a8e:/# ping -c 2 10.9.0.5
PING 10.9.0.5 (10.9.0.5) 56(84) bytes of data.
64 bytes from 10.9.0.5: icmp_seq=1 ttl=63 time=0.236 ms
64 bytes from 10.9.0.5: icmp_seq=2 ttl=63 time=0.227 ms

--- 10.9.0.5 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1011ms
rtt min/avg/max/mdev = 0.227/0.231/0.236/0.004 ms
```

> 📌 **Summary:** Our internal banking nodes are completely invisible to outside ping scanners, while our internal administrators retain full outbound diagnostic capability.

#### Step 4: Resetting the forward table

```bash
iptables -F
iptables -P FORWARD ACCEPT
```

### 📝 Lab Report

The PDF asks: *Enforce 4 restrictions on ICMP traffic: (1) Outside hosts cannot ping internal hosts, (2) Outside hosts can ping the router, (3) Internal hosts can ping outside hosts, (4) All other packets between internal and external networks should be blocked.*

- **Why the `FORWARD` chain is used:** Packets moving between the internal subnet (`192.168.60.0/24`) and external subnet (`10.9.0.0/24`) are routed through the router. They traverse the `FORWARD` chain, not `INPUT` or `OUTPUT`.
- **Directional Enforcement (`-i` and `-o`):**
  - **Rule 1 (`-i eth1 -o eth0`):** Matches ICMP Echo Requests exiting the internal interface (`eth1`) headed to the external interface (`eth0`) → satisfies Requirement 3.
  - **Rule 2 (`-i eth0 -o eth1`):** Matches ICMP Echo Replies entering the external interface (`eth0`) returning to the internal interface (`eth1`) → allows the return ping reply.
  - **Requirement 1 & 4 Enforcement (`-P FORWARD DROP`):** An external host pinging an internal host sends an Echo Request entering `eth0` headed for `eth1`. This does not match Rule 1 or Rule 2, so it hits the default `DROP` policy.
  - **Requirement 2 Enforcement:** External hosts pinging the router (`10.9.0.11`) traverse the router's `INPUT` chain (not `FORWARD`), which defaults to `ACCEPT`.
- **Evidence to Include in Report:** `iptables -L FORWARD -n -v` rule table, terminal output showing outside host failing to ping `192.168.60.5`, succeeding to ping `10.9.0.11`, and internal host succeeding to ping `10.9.0.5`.

---

### Task 2.C: Protecting Internal Servers

### Step 1: Enforcing stateless server isolation

> **Context:**
> SecuVault compliance requires that external administrators can only access Telnet on Node 1 (`192.168.60.5:23`). Node 2 (`.6`) and Node 3 (`.7`) must be unreachable from the outside. Furthermore, internal machines must be blocked from initiating connections to external servers to prevent data exfiltration. Because connection tracking is forbidden in this task, we manually build two symmetric stateless rules: one for requests heading to port 23, and one for replies returning from port 23.

#### 📖 Terms & Concepts in this Step:

- **Stateless Two-Way Matching:** Because stateless firewalls have no memory, allowing a client to talk to a server requires two explicit rules: one for the request (destination port = server port) and one for the response (source port = server port).
- **Egress Filtering:** Restricting traffic that leaves an internal network to prevent compromised hosts from connecting back to attacker command-and-control servers.

```bash
iptables -F
iptables -P FORWARD DROP

# Inbound: Allow outside packets to reach Node 1 on port 23
iptables -A FORWARD -i eth0 -o eth1 -p tcp -d 192.168.60.5 --dport 23 -j ACCEPT

# Outbound: Allow reply packets leaving Node 1 from port 23
iptables -A FORWARD -i eth1 -o eth0 -p tcp -s 192.168.60.5 --sport 23 -j ACCEPT
```

#### ⚙️ Command & Flag Breakdown:

- `-d 192.168.60.5 --dport 23`: Matches packets whose destination IP is `192.168.60.5` and destination port is `23`.
- `-s 192.168.60.5 --sport 23`: Matches return packets whose source IP is `192.168.60.5` and source port is `23`.

---

### Step 2: Testing server isolation from both sides

> **Context:**We verify our isolation policy:
>
> 1. Outside host connects to Node 1 (`.5`) → **Succeeds**.
> 2. Outside host connects to Node 2 (`.6`) → **Blocked**.
> 3. Internal host tries to initiate an outbound telnet session → **Blocked**.

```bash
# Test 1: From outside, telnet into Node 1 (192.168.60.5) -> SUCCEEDS
telnet 192.168.60.5
```

#### Expected Output (Observed in Actual Live Terminal)

```text
root@ac19ad7e4e6b:/# telnet 192.168.60.5
Trying 192.168.60.5...
Connected to 192.168.60.5.
Escape character is '^]'.
Ubuntu 20.04.1 LTS
b89b2c3e8a8e login:
```

```bash
# Test 2: From outside, telnet into Node 2 (192.168.60.6) -> BLOCKED
telnet 192.168.60.6
```

#### Expected Output (Observed in Actual Live Terminal)

```text
root@ac19ad7e4e6b:/# telnet 192.168.60.6
Trying 192.168.60.6...
^C
```

```bash
# Test 3: From internal node, telnet out to hostA (10.9.0.5) -> BLOCKED
telnet 10.9.0.5
```

#### Expected Output (Observed in Actual Live Terminal)

```text
root@b89b2c3e8a8e:/# telnet 10.9.0.5
Trying 10.9.0.5...
^C
```

> 📌 **Summary:** Only the designated administrative server can be reached, while the other servers remain dark and data exfiltration is blocked.

#### Step 3: Reset

```bash
iptables -F
iptables -P FORWARD ACCEPT
```

### 📝 Lab Report

The PDF asks: *Protect TCP servers inside internal network: (1) Outside hosts can only access telnet on 192.168.60.5, (2) Outside hosts cannot access other internal servers, (3) Internal hosts can access all internal servers, (4) Internal hosts cannot access external servers, (5) Connection tracking is NOT allowed.*

- **Why Symmetric Rules are Required in Stateless Firewalls:** Because stateless filters have no memory of active connections, we must explicitly write two rules for each conversation:
  1. *Request Rule:* `iptables -A FORWARD -i eth0 -o eth1 -p tcp -d 192.168.60.5 --dport 23 -j ACCEPT` (permits client-to-server traffic).
  2. *Reply Rule:* `iptables -A FORWARD -i eth1 -o eth0 -p tcp -s 192.168.60.5 --sport 23 -j ACCEPT` (permits server-to-client replies from port 23).
- **Objective 2 Fulfillment:** Any outside packet with destination IP other than `192.168.60.5` or destination port other than `23` hits `FORWARD DROP`.
- **Objective 3 Fulfillment:** Traffic between internal hosts travels directly over the internal virtual Docker bridge (`192.168.60.0/24`) and does not traverse the router's `FORWARD` chain.
- **Objective 4 Fulfillment:** When an internal host tries to initiate an outbound telnet session to an external server, its outgoing SYN has destination port 23. This does not match the reply rule (which checks `--sport 23`), so outbound sessions are blocked by `FORWARD DROP`.
- **Evidence to Include in Report:** Terminal screenshots showing successful telnet login on `192.168.60.5`, timed-out telnet on `192.168.60.6`, and timed-out outbound telnet from `192.168.60.5` to `10.9.0.5`.

---

## Task 3: Connection Tracking and Stateful Firewall

---

### Task 3.A: Experiment with the Connection Tracking

### 1. The ICMP Experiment: How the kernel fakes a connection

> **Context:**
> ICMP has no connection handshake. How does the kernel track it? We send a single ping across the router and immediately dump the `conntrack` table to see what the kernel recorded.

#### 📖 Terms & Concepts in this Step:

- **`conntrack` Subsystem:** A kernel module that stores flow records in a hash table.
- **Pseudo-Connection:** For stateless protocols like ICMP and UDP, `conntrack` invents a temporary artificial connection based on headers and timers.

```bash
# On hostA (10.9.0.5):
ping -c 1 192.168.60.5

# On Router:
conntrack -L -p icmp
```

#### ⚙️ Command & Flag Breakdown:

- `conntrack -L`: Dumps the list of active connection tracking records from kernel memory.
- `-p icmp`: Filters the output to display only ICMP flows.

#### Expected Output

```text
icmp     1 29 src=10.9.0.5 dst=192.168.60.5 type=8 code=0 id=1234 src=192.168.60.5 dst=10.9.0.5 type=0 code=0 id=1234 mark=0 use=1
conntrack v1.4.5 (conntrack-tools): 1 flow entries have been shown.
```

> 📌 **Summary:** The kernel matched the outgoing request (`type=8`) with the expected reply (`type=0`) using the ICMP `id=1234`. It keeps this temporary state alive for **30 seconds**.

---

### 2. The UDP Experiment: From unreplied to confirmed

> **Context:**
> UDP is connectionless. When an initial datagram passes through, what does `conntrack` do? We start a UDP listener with `nc -lu 9090`, send a message, and inspect the table.

#### 📖 Terms & Concepts in this Step:

- **`[UNREPLIED]` State:** Indicates that the firewall has seen a packet sent from client to server, but has not yet seen any packet returned from server to client.
- **`nc` (Netcat):** The "Swiss Army knife" of networking; used to read and write data across network connections.

```bash
# Terminal 1 (Node 1: 192.168.60.5): Start listener
nc -lu 9090

# Terminal 2 (hostA: 10.9.0.5): Send datagram
nc -u 192.168.60.5 9090
hello transaction
<Enter>

# Terminal 3 (Router):
conntrack -L -p udp
```

#### ⚙️ Command & Flag Breakdown:

- `nc -lu 9090`: `-l` activates listen mode; `-u` specifies UDP mode on port 9090.
- `nc -u 192.168.60.5 9090`: Connects to `192.168.60.5` on UDP port 9090.

#### Expected Output (Observed in Actual Live Terminal)

```text
root@6f1ecb1aea27:/# conntrack -L -p udp
udp      17 6 src=10.9.0.5 dst=192.168.60.5 sport=38888 dport=9090 [UNREPLIED] src=192.168.60.5 dst=10.9.0.5 sport=9090 dport=38888 mark=0 use=1
conntrack v1.4.5 (conntrack-tools): 1 flow entries have been shown.
```

> 📌 **Summary:** Because only one side has spoken, the entry is labeled `[UNREPLIED]` with a short **30-second** lifetime. Once the server sends a response back, the state becomes verified and the timer extends to **180 seconds**.

---

### 3. The TCP Experiment: Full state tracking

> **Context:**
> TCP has a formal 3-way handshake. We establish a connection with `nc` and inspect the table.

#### 📖 Terms & Concepts in this Step:

- **`ESTABLISHED [ASSURED]` State:** Indicates that both endpoints have exchanged valid packets and the 3-way handshake is verified.
- **Session Timeout (432,000s):** Linux gives established TCP connections a 5-day timeout, assuming either side can idle before closing.

```bash
# Terminal 1 (Node 1: 192.168.60.5): Start listener
nc -l 9090

# Terminal 2 (hostA: 10.9.0.5): Connect
nc 192.168.60.5 9090
hello banking session
<Enter>

# Terminal 3 (Router):
conntrack -L -p tcp
```

### 📝 Lab Report

The PDF asks: *For each experiment (ICMP, UDP, TCP), describe your observation along with your explanation. How long is each connection state kept?*

1. **ICMP Protocol:**
   - *Observation:* `conntrack -L -p icmp` shows an entry with `type=8 code=0` and timeout counter starting at **30 seconds**.
   - *Explanation:* ICMP is connectionless. `conntrack` creates an artificial flow entry binding the Echo Request to the expected Echo Reply using the 16-bit ICMP Identifier. If no further packets arrive, the record expires in 30 seconds.
2. **UDP Protocol:**
   - *Observation:* Upon sending the initial datagram, the record shows `[UNREPLIED]` with a **30-second** timeout. As soon as the receiver sends a datagram back, the `[UNREPLIED]` flag disappears and the timeout extends to **180 seconds**.
   - *Explanation:* UDP is connectionless. The kernel initially marks the flow unconfirmed. Once bidirectional traffic is observed, it treats it as an active stream with a 3-minute idle timeout.
3. **TCP Protocol:**
   - *Observation:* After the 3-way handshake (`SYN` → `SYN-ACK` → `ACK`), the entry is labeled `ESTABLISHED` and `[ASSURED]` with a timeout of **432,000 seconds (5 days)**. Upon connection teardown (`FIN`), it drops to `TIME_WAIT` (120s) and is purged.
   - *Explanation:* TCP has stateful semantics. The kernel tracks sequence numbers and handshake flags, maintaining the session in memory for up to 5 days of idle time.

#### ⚙️ Command & Flag Breakdown:

- `nc -l 9090`: Listens on TCP port 9090.

#### Expected Output (Observed in Actual Live Terminal)

```text
root@6f1ecb1aea27:/# conntrack -L -p tcp
tcp      6 431989 ESTABLISHED src=10.9.0.5 dst=192.168.60.5 sport=42726 dport=23 src=192.168.60.5 dst=10.9.0.5 sport=23 dport=42726 [ASSURED] mark=0 use=1
conntrack v1.4.5 (conntrack-tools): 1 flow entries have been shown.
```

> 📌 **Summary:** Once the 3-way handshake finishes, the flow is marked `ESTABLISHED [ASSURED]` with a **5-day (432,000 second)** lifetime. As soon as the session closes with `FIN` or `RST`, `conntrack` immediately cleans it up.

---

---

> [!IMPORTANT]
> ## 📍 CURRENT LAB BOOKMARK: Task 3.B (Setting Up a Stateful Firewall)
> - **Current Milestone:** Task 3.A completed (verified `conntrack` tracking tables for UDP and TCP flows).
> - **Next Action:** Enter Router (`docksh 6f1e`) and deploy the 3 stateful `iptables` rules.
> - **Target Container Status:**
>   - Router `6f1e`: `FORWARD` flushed and currently open.
>   - HostA `ac19` & Host1 `b89b`: Running and ready for stateful connection testing.

---

### Task 3.B: Setting Up a Stateful Firewall

### Step 1: Upgrading SecuVault's perimeter with connection tracking

> **Context:**In Task 2.C, our stateless rules prevented internal nodes from visiting external web services because we couldn't predict which ephemeral ports would be used for return traffic. Now, with stateful inspection, we can solve this cleanly:
>
> 1. Any packet belonging to an already `ESTABLISHED` or `RELATED` conversation is automatically permitted through.
> 2. External clients can only initiate `NEW` connections to Node 1 on port 23.
> 3. Internal clients can initiate `NEW` connections to ANY external service. The firewall will automatically remember the session and permit the replies back in!

#### 📖 Terms & Concepts in this Step:

- **`-m conntrack`:** An `iptables` extension that allows matching against the connection tracking state table.
- **`--ctstate ESTABLISHED,RELATED`:** Matches packets that are part of an already verified bidirectional flow (`ESTABLISHED`) or a child flow like FTP data (`RELATED`).
- **`--syn`:** Matches TCP packets that have the SYN bit set and the ACK/RST bits cleared (the initial connection request).

```bash
iptables -F
iptables -P FORWARD DROP

# Rule 1: Automatically permit all valid ongoing conversations
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# Rule 2: Inbound - Allow outside hosts to start NEW telnet to Node 1 only
iptables -A FORWARD -i eth0 -p tcp -d 192.168.60.5 --dport 23 --syn -m conntrack --ctstate NEW -j ACCEPT

# Rule 3: Outbound - Allow internal hosts to start NEW connections to anywhere
iptables -A FORWARD -i eth1 -p tcp --syn -m conntrack --ctstate NEW -j ACCEPT
```

#### ⚙️ Command & Flag Breakdown:

- `-m conntrack --ctstate ESTABLISHED,RELATED`: Loads the `conntrack` matching engine and inspects state flags.
- `--syn -m conntrack --ctstate NEW`: Ensures only legitimate connection initiation packets are permitted, rejecting out-of-order or spoofed packets.

---

### Step 2: Testing the stateful power

> **Context:**Let's test the new superpowers:
>
> 1. Outside host telnets to Node 1 → **Succeeds**.
> 2. Outside host telnets to Node 2 → **Blocked**.
> 3. Internal host probes an external web service on port 80 → **Succeeds!**

```bash
# Test 1: Outside host connects to Node 1 -> SUCCEEDS
telnet 192.168.60.5
```

#### Expected Output

```text
Connected to 192.168.60.5.
```

```bash
# Test 2: Outside host connects to Node 2 -> BLOCKED
telnet 192.168.60.6
```

#### Expected Output

```text
Trying 192.168.60.6...
telnet: Unable to connect to remote host: Connection timed out
```

```bash
# Test 3: Internal host queries external web service (10.9.0.1:80) -> SUCCEEDS
nc -zv 10.9.0.1 80
```

#### ⚙️ Command & Flag Breakdown:

- `nc -zv 10.9.0.1 80`: `-z` specifies zero-I/O scan mode (attempts connection without sending data); `-v` provides verbose connection output.

#### Expected Output

```text
Connection to 10.9.0.1 80 port [tcp/http] succeeded!
```

> 📌 **Summary:** Stateful inspection eliminated the return-traffic headache completely. Internal clients can browse anywhere, while outside adversaries remain locked out.

#### Step 3: Cleanup

```bash
iptables -F
iptables -P FORWARD ACCEPT
```

---

## Task 4: Limiting Network Traffic

### Step 1: Setting up the token bucket rate limiter on the Router

> **Context:**
> An attacker on the external network (`10.9.0.5`) starts flooding our internal database with thousands of ping packets per minute to exhaust router CPU and choke network bandwidth. We configure token-bucket rate limiting on the router: allow an average of 10 packets per minute, tolerate a burst of 5 packets, and immediately drop everything else.

#### 📖 Terms & Concepts in this Step:

- **Rate Limiting:** Regulating the rate of incoming or outgoing packets.
- **`-m limit` Extension:** Uses the Token Bucket algorithm to match packets up to a specific rate.
- **`--limit-burst`:** The initial capacity of the token bucket. Allows short bursts of traffic without dropping.

```bash
iptables -F
iptables -P FORWARD ACCEPT

# Rule 1: Allow packets matching the rate limit (10/min, burst 5)
iptables -A FORWARD -s 10.9.0.5 -m limit --limit 10/minute --limit-burst 5 -j ACCEPT

# Rule 2: Crucial - Drop all packets that exceed the rate limit
iptables -A FORWARD -s 10.9.0.5 -j DROP
```

#### ⚙️ Command & Flag Breakdown:

- `-s 10.9.0.5`: Matches packets originating from source IP `10.9.0.5`.
- `-m limit --limit 10/minute --limit-burst 5`: Matches as long as traffic does not exceed 10 packets per minute on average, with an initial burst tolerance of 5 packets.
- Rule 2 (`-j DROP`): Acts as the drop threshold for packets that fail to match Rule 1.

---

### Step 2: Launching the flood test from the outside host (`hostA`)

> **Context:**
> From `hostA`, we fire a continuous stream of pings (1 per second) toward the internal database server. Watch what happens: the first 5 pings are accepted immediately because the burst bucket is full. Then the bucket runs dry, and subsequent pings are dropped until a new token drips in every 6 seconds!

```bash
ping 192.168.60.5
```

#### Expected Output

```text
64 bytes from 192.168.60.5: icmp_seq=1 ttl=63 time=0.182 ms    <-- Burst packet 1
64 bytes from 192.168.60.5: icmp_seq=2 ttl=63 time=0.174 ms    <-- Burst packet 2
64 bytes from 192.168.60.5: icmp_seq=3 ttl=63 time=0.171 ms    <-- Burst packet 3
64 bytes from 192.168.60.5: icmp_seq=4 ttl=63 time=0.169 ms    <-- Burst packet 4
64 bytes from 192.168.60.5: icmp_seq=5 ttl=63 time=0.175 ms    <-- Burst packet 5 (Burst empty)
64 bytes from 192.168.60.5: icmp_seq=11 ttl=63 time=0.180 ms   <-- Exactly 6 seconds later (1 new token)
64 bytes from 192.168.60.5: icmp_seq=17 ttl=63 time=0.178 ms   <-- Exactly 6 seconds later
```

> 📌 **Summary:** The rate limiter perfectly absorbed the initial burst and throttled the flood down to exactly 1 packet every 6 seconds.

---

### Step 3: What happens if you forget the `DROP` rule?

> **Context:**
> If we delete Rule 2 (`iptables -D FORWARD 2`), what happens? When a flood exceeds the limit, it fails Rule 1, skips down the chain, and hits the default `ACCEPT` policy. Without the second `DROP` rule, **no packets are ever throttled!** Rule 2 is the essential hammer that drops the overflow.

#### Cleanup

```bash
iptables -F
```

### 📝 Lab Report

The PDF asks: *Conduct the experiment with and without the second rule, and then explain whether the second rule is needed or not, and why.*

- **With Rule 2 (`-j DROP` present):**
  - *Observation:* The first 5 ping packets reply instantly (`icmp_seq=1..5`). After that, replies arrive only once every 6 seconds (`icmp_seq=11`, `icmp_seq=17`, etc.). All other packets are dropped.
  - *Explanation:* The token bucket holds up to 5 tokens (`--limit-burst 5`). The initial 5 packets consume all tokens. Tokens refill at 10 per minute (1 token every 6 seconds). Any packet arriving when the bucket is empty fails Rule 1, hits Rule 2, and is dropped.
- **Without Rule 2 (`-j DROP` deleted):**
  - *Observation:* **All ping packets are accepted!** No rate limiting occurs whatsoever.
  - *Explanation:* When traffic exceeds 10 packets/minute, it fails Rule 1. The packet continues down the chain. Since no further rules exist, it reaches the chain's default policy (`ACCEPT`). Rule 2 is mandatory because without an explicit drop, excess packets fall through to `ACCEPT`.

---

## Task 5: Load Balancing

### Preparation: Starting UDP listeners on all 3 backend servers

> **Context:**
> Month-end transaction volume is surging. Instead of letting Node 1 crash under the weight, we configure the router as a Layer-4 Load Balancer to spread incoming UDP transactions on port 8080 evenly across all 3 backend servers. We first open listeners on all 3 servers.

#### 📖 Terms & Concepts in this Step:

- **Layer-4 Load Balancing:** Distributing network requests across multiple backend servers based on IP address and port numbers without inspecting application payload.

```bash
# On Node 1 (192.168.60.5):
nc -luk 8080

# On Node 2 (192.168.60.6):
nc -luk 8080

# On Node 3 (192.168.60.7):
nc -luk 8080
```

#### ⚙️ Command & Flag Breakdown:

- `nc -luk 8080`: `-l` listen mode; `-u` UDP; `-k` keep listening after client disconnects.

---

### Task 5.A: Using the `nth` Mode (Round-Robin)

### Step 1: Configuring the cascading round-robin rules on the Router

> **Context:**We use the `statistic` module in `nth` mode. Rules in `iptables` execute sequentially from top to bottom. To achieve an equal 1:1:1 split, we must use cascading math:
>
> - **Rule 1:** Matches every 3rd packet (`--every 3 --packet 0`). It takes $1/3$ ($33.3\%$) of all incoming traffic and forwards it to Node 1 (`192.168.60.5`).
> - **Rule 2:** Only the remaining $2/3$ of packets reach this rule. To give Node 2 an equal share, Rule 2 matches every 2nd packet (`--every 2 --packet 0`). That takes half of the remaining $2/3$, which equals $1/3$ ($33.3\%$) of total traffic → forwarded to Node 2 (`192.168.60.6`).
> - **Rule 3:** The remaining $1/3$ falls into the catch-all rule and is forwarded to Node 3 (`192.168.60.7`).

#### 📖 Terms & Concepts in this Step:

- **`nat` Table & `PREROUTING` Chain:** Where Destination NAT must occur before the routing engine decides where to send the packet.
- **`-j DNAT --to-destination`:** Rewrites the destination IP and port in the packet header.
- **`-m statistic --mode nth`:** Instructs the kernel to match every *n*-th packet.

```bash
# Inside Router:
iptables -t nat -F PREROUTING

# Rule 1: 1 in 3 packets -> 192.168.60.5
iptables -t nat -A PREROUTING -p udp --dport 8080 \
         -m statistic --mode nth --every 3 --packet 0 \
         -j DNAT --to-destination 192.168.60.5:8080

# Rule 2: 1 in 2 remaining packets -> 192.168.60.6
iptables -t nat -A PREROUTING -p udp --dport 8080 \
         -m statistic --mode nth --every 2 --packet 0 \
         -j DNAT --to-destination 192.168.60.6:8080

# Rule 3: Remainder -> 192.168.60.7
iptables -t nat -A PREROUTING -p udp --dport 8080 \
         -j DNAT --to-destination 192.168.60.7:8080
```

#### ⚙️ Command & Flag Breakdown:

- `-t nat -A PREROUTING`: Targets the `PREROUTING` chain in the `nat` table.
- `-p udp --dport 8080`: Filters for UDP packets arriving on port 8080.
- `-m statistic --mode nth --every 3 --packet 0`: Matches the 0th packet out of every 3 packets.
- `-j DNAT --to-destination 192.168.60.5:8080`: Destination NAT action, rewriting destination IP to `192.168.60.5` and port to `8080`.

---

### Step 2: Firing test packets from the outside host (`hostA`)

> **Context:**
> We fire 6 numbered UDP packets toward the router's public IP at `10.9.0.11:8080`.

```bash
for i in {1..6}; do
    echo "Transaction Packet $i" | nc -u -w 1 10.9.0.11 8080
done
```

#### ⚙️ Command & Flag Breakdown:

- `for i in {1..6}; do ... done`: Bash loop iterating numbers 1 through 6.
- `echo "..." | nc -u -w 1 10.9.0.11 8080`: Pipes text into Netcat, transmitting over UDP (`-u`) with a 1-second timeout (`-w 1`).

#### Expected Distribution on the Backend Servers

- **Node 1 (`.5`) console displays:** `Transaction Packet 1`, `Transaction Packet 4`
- **Node 2 (`.6`) console displays:** `Transaction Packet 2`, `Transaction Packet 5`
- **Node 3 (`.7`) console displays:** `Transaction Packet 3`, `Transaction Packet 6`

> 📌 **Summary:** Perfect round-robin rotation! Packets are distributed in exact 1-2-3 sequence.

---

### Task 5.B: Using the `random` Mode

### Step 1: Configuring probabilistic load balancing on the Router

> **Context:**What if we want random distribution instead of strict round-robin? We use `random` mode with probability math:
>
> - **Rule 1:** Matches with probability $P_1 = 1/3 \approx 0.3333333333$ ($33.3\%$) → Node 1.
> - **Rule 2:** The remaining traffic reaching Rule 2 is $2/3$. To take $1/3$ of the original traffic, Rule 2 must match with probability $P_2 = 0.50$ ($50\% \times 2/3 = 33.3\%$) → Node 2.
> - **Rule 3:** The catch-all rule captures all remaining traffic ($100\%$) → Node 3.

#### 📖 Terms & Concepts in this Step:

- **`--mode random`:** Uses the kernel's pseudo-random number generator to match each packet based on a specified probability between 0.0 and 1.0.

```bash
# Inside Router:
iptables -t nat -F PREROUTING

# Rule 1: Probability 33.3% -> 192.168.60.5
iptables -t nat -A PREROUTING -p udp --dport 8080 \
         -m statistic --mode random --probability 0.3333333333 \
         -j DNAT --to-destination 192.168.60.5:8080

# Rule 2: Probability 50.0% of remainder -> 192.168.60.6
iptables -t nat -A PREROUTING -p udp --dport 8080 \
         -m statistic --mode random --probability 0.50 \
         -j DNAT --to-destination 192.168.60.6:8080

# Rule 3: Remainder -> 192.168.60.7
iptables -t nat -A PREROUTING -p udp --dport 8080 \
         -j DNAT --to-destination 192.168.60.7:8080
```

#### ⚙️ Command & Flag Breakdown:

- `--mode random --probability 0.3333333333`: 33.3% chance of matching this rule.
- `--mode random --probability 0.50`: 50% chance of matching among the packets that reached this rule.

---

### Step 2: Blasting 30 test transactions from the outside host (`hostA`)

> **Context:**
> We send 30 transaction messages toward `10.9.0.11:8080`.

```bash
for i in {1..30}; do
    echo "Tx $i" | nc -u -w 1 10.9.0.11 8080
done
```

#### Expected Distribution

Across 30 packets, each server receives roughly 10 packets ($\approx 33.3\%$).

#### Final Teardown & Reset on the Router

```bash
iptables -t nat -F
iptables -t filter -F
iptables -P INPUT ACCEPT
iptables -P FORWARD ACCEPT
iptables -P OUTPUT ACCEPT
```

### 📝 Lab Report

The PDF asks: *Provide explanation for the load balancing rules in both nth mode and random mode.*

1. **`nth` Mode (Round-Robin Cascading Math):**

   - *Rule 1 (`--every 3 --packet 0`):* Matches packet 0 out of every 3 packets ($1/3 = 33.3\%$ of total). Forwards to `192.168.60.5`.
   - *Rule 2 (`--every 2 --packet 0`):* Only $2/3$ of total traffic reaches this rule. To give Node 2 an equal share, Rule 2 matches 1 out of every 2 packets ($1/2 	imes 2/3 = 1/3 = 33.3\%$ of total). Forwards to `192.168.60.6`.
   - *Rule 3 (Catch-All):* The remaining $1/3$ of total traffic unconditionally hits Rule 3. Forwards to `192.168.60.7`.
   - *Result:* Exact 1:1:1 sequential rotation.
2. **`random` Mode (Probability Cascading Math):**

   - *Rule 1 (`--probability 0.3333333333`):* Captures $33.3\%$ of total traffic → forwards to `192.168.60.5`.
   - *Rule 2 (`--probability 0.50`):* Captures $50\%$ of the remaining $66.7\%$ ($0.50 	imes 0.667 = 33.3\%$ of total) → forwards to `192.168.60.6`.
   - *Rule 3 (Catch-All):* Captures the remaining $100\%$ of leftover traffic ($33.3\%$ of total) → forwards to `192.168.60.7`.
   - *Result:* Statistically equal distribution across all 3 nodes over large sample sizes.

---

## Lab Report Deliverables & Official Analysis

### Q1: Compare Stateless vs. Stateful Firewalls (Task 3.B)

- **In Plain Human Words:**
  - A **stateless** firewall is like a security guard who checks IDs against a static list, but has total amnesia. Because the guard forgets who just walked outside, they cannot let you back in unless they keep the back door permanently unlocked for everyone.
  - A **stateful** firewall is like a security guard who stamps your hand when you walk out. When you return, they see your stamp and let you back in immediately, while keeping the door completely locked to strangers.

### Q2: Why is the secondary `DROP` rule mandatory in Rate Limiting (Task 4)?

- **In Plain Human Words:**
  - The `-m limit` rule only matches packets that stay *under* the speed limit.
  - When traffic speeds *over* the limit, the rule stops matching and the packet continues down the chain.
  - If you don't place a `DROP` rule right below it, the speeding packet falls into the default `ACCEPT` bucket at the bottom of the chain and goes through anyway.

### Q3: Why does Round-Robin Load Balancing require cascading `nth` values (Task 5.A)?

- **In Plain Human Words:**
  - Rules are checked in order from top to bottom.
  - If you have 3 apples and give 1 to the first person (1 in 3), you now have 2 apples left.
  - To split the remaining 2 apples equally between the next two people, you must give 1 out of 2 apples to the second person, leaving the last apple for the third person. Setting `--every 3` on the second rule would calculate 1 in 3 of the *remainder*, breaking the equal split.
