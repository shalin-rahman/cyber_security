# SEED Labs: Firewall Exploration Lab Guide (Step-by-Step with Mission Scenario)

**Course Reference:** Computer & Internet Security / Network Security (SEED Labs)  
**Lab Manual Reference:** [Web_Firewall.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Web_Firewall.pdf)  
**Target Environment:** SEED Ubuntu 20.04 VM (`seed` / `dees`)  
**Network Topology:** External Network `10.9.0.0/24` (VM/Attacker `10.9.0.1`, HostA `10.9.0.5`), Edge Gateway Router `10.9.0.11`/`192.168.60.11`, Internal Secure Subnet `192.168.60.0/24` (`192.168.60.5`, `192.168.60.6`, `192.168.60.7`)

---

## 🛡️ The Operational Story: Defending SecuVault Financial Systems

### The Scenario & Threat Model

You have recently been appointed as the **Lead Network Security Engineer** for **SecuVault Systems**, a financial technology company processing sensitive financial transaction data.

SecuVault’s infrastructure consists of two network zones connected by a dual-homed Linux edge router:
1. **The External Zone (`10.9.0.0/24`):** An untrusted public DMZ subnet. It contains external clients, remote branch hosts (`10.9.0.5`), and active threat actors (`10.9.0.1`) probing company defenses.
2. **The Internal Secure Zone (`192.168.60.0/24`):** The core corporate subnet hosting three mission-critical backend banking application servers:
   - `192.168.60.5` (Database & Transaction Node 1)
   - `192.168.60.6` (Core Ledger & Banking Node 2)
   - `192.168.60.7` (Auditing & Settlement Node 3)
3. **The Edge Perimeter Router (`10.9.0.11` on eth0 / `192.168.60.11` on eth1):** The single point of entry and defense controlling all routed traffic between the public Internet and internal financial vaults.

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

### The Mission Arc Across the Lab Steps

- **Act 0 (Reconnaissance & Perimeter Initialization):** Boot and verify the dual-homed edge router and backend servers using Docker Compose.
- **Act 1 (Deep Kernel Defense & Netfilter):** An insider threat attempt is discovered exfiltrating telemetry data to an external DNS resolver (`8.8.8.8`). You write a custom Linux Loadable Kernel Module (LKM) leveraging kernel-space Netfilter hooks to intercept and kill unauthorized outbound DNS and stealth the host from ping sweeps and telnet reconnaissance.
- **Act 2 (Perimeter Lockdown with Stateless iptables):** Adversaries on the external subnet begin scanning the edge router and attempting telnet logins into internal ledger nodes. You construct stateless filtering rules on the router: stealthing the router interface, completely isolating the internal network from outside pings, and locking down telnet access exclusively to Node 1 while preventing data leakage out.
- **Act 3 (The Dynamic Session Challenge & Stateful Inspection):** Financial operators complain that stateless rules break outbound cloud API queries because ephemeral return ports are blocked. You deploy a stateful firewall using Linux `conntrack` (connection tracking) to automatically track two-way sessions (`ESTABLISHED,RELATED`), allowing authorized outbound enterprise sessions without punching dangerous holes in the perimeter.
- **Act 4 (Mitigating Denial-of-Service Floods):** External attackers launch an ICMP Ping flood aiming to exhaust router CPU and bandwidth. You apply token-bucket rate limiting (`-m limit`) with burst thresholds to preserve service availability.
- **Act 5 (Transaction Load Balancing under Peak Volume):** During month-end payroll settlement, incoming UDP transaction volume overwhelms Node 1. You configure the edge router as an intelligent layer-4 load balancer using iptables' `statistic` module, distributing incoming requests evenly across all three backend nodes via round-robin (`nth`) and probabilistic (`random`) routing.

---

## Table of Contents

1. [📋 Quick Copy Command Cheatsheet](#-quick-copy-command-cheatsheet)
2. [Task 0: Perimeter Bringup & Container Topology](#task-0-perimeter-bringup--container-topology)
3. [Task 1: Deep Kernel Defense (LKM & Netfilter)](#task-1-deep-kernel-defense-lkm--netfilter)
   - [Task 1.A: Building the First Kernel Sensor (`hello.c`)](#task-1a-building-the-first-kernel-sensor-helloc)
   - [Task 1.B: Intercepting Network Flows with Netfilter](#task-1b-intercepting-network-flows-with-netfilter)
     - [Subtask 1: Neutralizing Covert DNS Exfiltration to 8.8.8.8](#subtask-1-neutralizing-covert-dns-exfiltration-to-8888)
     - [Subtask 2: Mapping Packet Traversal Across All 5 Netfilter Hooks](#subtask-2-mapping-packet-traversal-across-all-5-netfilter-hooks)
     - [Subtask 3: Stealthing Against Ping Sweeps & Telnet Probes](#subtask-3-stealthing-against-ping-sweeps--telnet-probes)
4. [Task 2: Perimeter Hardening via Stateless `iptables`](#task-2-perimeter-hardening-via-stateless-iptables)
   - [Task 2.A: Fortifying the Edge Router](#task-2a-fortifying-the-edge-router)
   - [Task 2.B: Shielding the Internal Banking Subnet](#task-2b-shielding-the-internal-banking-subnet)
   - [Task 2.C: Restricting Backend Server Access](#task-2c-restricting-backend-server-access)
5. [Task 3: Stateful Firewalling & Dynamic Connection Tracking](#task-3-stateful-firewalling--dynamic-connection-tracking)
   - [Task 3.A: Dissecting Kernel Connection Tracking (`conntrack -L`)](#task-3a-dissecting-kernel-connection-tracking-conntrack--l)
   - [Task 3.B: Deploying Stateful Policy for Dynamic Outbound Enterprise Access](#task-3b-deploying-stateful-policy-for-dynamic-outbound-enterprise-access)
6. [Task 4: Throttling Denial-of-Service Attacks (`-m limit`)](#task-4-throttling-denial-of-service-attacks--m-limit)
7. [Task 5: High-Availability Load Balancing for Banking Nodes (`-m statistic`)](#task-5-high-availability-load-balancing-for-banking-nodes--m-statistic)
   - [Task 5.A: Round-Robin Distribution (`nth` Mode)](#task-5a-round-robin-distribution-nth-mode)
   - [Task 5.B: Probabilistic Distribution (`random` Mode)](#task-5b-probabilistic-distribution-random-mode)
8. [Lab Report Deliverables & Official Analysis](#lab-report-deliverables--official-analysis)

---

## 📋 Quick Copy Command Cheatsheet

> [!TIP]
> Click the **Copy** button on the top-right of any command block.  
> **Default VM Credentials:** Username `seed`, Password `dees`.  
> **Key Aliases in SEED VM:** `dcbuild`, `dcup`, `dcdown`, `dockps`, `docksh <id>`.

---

## Task 0: Perimeter Bringup & Container Topology

> 🎯 **Mission Context:** As our first operational act at SecuVault, we must boot the containerized network topology representing the corporate perimeter and verify that the edge router connects both subnets.

### Step 1: Navigate to lab directory & build/start containers

```bash
cd ~/Downloads/Labsetup
docker-compose build
docker-compose up -d
```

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

### Step 2: List running containers and their short IDs

```bash
dockps
```

#### Expected Output

```text
b1004832e275  hostA-10.9.0.5
0af4ea7a3e2e  hostB-10.9.0.6
9652715c8e0a  hostC-10.9.0.7
c419a712f88d  seed-router
```

> **Operational Note:** To enter any node's console, run `docksh <short-id>`. For example, `docksh c419` enters the router container.

---

## Task 1: Deep Kernel Defense (LKM & Netfilter)

> 🎯 **Mission Context:** Traditional user-space firewalls cannot inspect or block packets before the kernel protocol stack processes them. To achieve maximum performance and low-level control, SecuVault requires custom Loadable Kernel Modules (LKMs) that register directly with Linux Netfilter hooks.

---

### Task 1.A: Building the First Kernel Sensor (`hello.c`)

> 🎯 **Mission Context:** Before attaching network filters, verify that our developer toolchain can compile, inject, and safely remove custom code within the running Linux kernel.

#### Source Code: `hello.c`

```c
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
```

#### Step 1: Compile the kernel module using Makefile

```bash
cd ~/Downloads/Labsetup/packet_filter
make
```

#### Expected Output

```text
make -C /lib/modules/5.4.0-54-generic/build M=/home/seed/Downloads/Labsetup/packet_filter modules
make[1]: Entering directory '/usr/src/linux-headers-5.4.0-54-generic'
  CC [M]  /home/seed/Downloads/Labsetup/packet_filter/hello.o
  Building modules, stage 2.
  MODPOST 1 modules
  CC [M]  /home/seed/Downloads/Labsetup/packet_filter/hello.mod.o
  LD [M]  /home/seed/Downloads/Labsetup/packet_filter/hello.ko
make[1]: Leaving directory '/usr/src/linux-headers-5.4.0-54-generic'
```

#### Step 2: Inspect module metadata

```bash
modinfo hello.ko
```

#### Expected Output

```text
filename:       /home/seed/Downloads/Labsetup/packet_filter/hello.ko
description:    A simple hello world LKM
author:         SEED Labs
license:        GPL
srcversion:     A1B2C3D4E5F67890
depends:        
retpoline:      Y
name:           hello
vermagic:       5.4.0-54-generic SMP mod_unload modversions 
```

#### Step 3: Insert module into Linux kernel

```bash
sudo insmod hello.ko
lsmod | grep hello
```

#### Expected Output

```text
hello                  16384  0
```

#### Step 4: Verify module initialization message in kernel log

```bash
dmesg | tail -n 5
```

#### Expected Output

```text
[ 1425.321890] Hello World!
```

#### Step 5: Remove module from Linux kernel and verify exit message

```bash
sudo rmmod hello
dmesg | tail -n 5
```

#### Expected Output

```text
[ 1425.321890] Hello World!
[ 1460.812450] Bye-bye World!.
```

---

### Task 1.B: Intercepting Network Flows with Netfilter

> 🎯 **Mission Context:** SecuVault threat intelligence indicates malware is attempting data exfiltration over covert UDP channels targeting Google's public DNS resolver (`8.8.8.8:53`). We construct an active packet interceptor.
>
> **Kernel API Note (Ubuntu 20.04):** Uses `nf_register_net_hook(&init_net, &nfho)` and `nf_unregister_net_hook(&init_net, &nfho)`.

---

#### Subtask 1: Neutralizing Covert DNS Exfiltration to 8.8.8.8

#### Source Code: `seedFilter.c`

```c
#include <linux/kernel.h>
#include <linux/module.h>
#include <linux/netfilter.h>
#include <linux/netfilter_ipv4.h>
#include <linux/ip.h>
#include <linux/tcp.h>
#include <linux/udp.h>
#include <linux/inet.h>

static struct nf_hook_ops hook1, hook2;

unsigned int blockUDP(void *priv, struct sk_buff *skb,
                      const struct nf_hook_state *state)
{
    struct iphdr *iph;
    struct udphdr *udph;
    u32 ip_addr;
    char ip[16] = "8.8.8.8";

    // Convert dotted-decimal IP to 32-bit network binary
    in4_pton(ip, -1, (u8 *)&ip_addr, '\0', NULL);

    iph = ip_hdr(skb);
    if (iph->protocol == IPPROTO_UDP) {
        udph = udp_hdr(skb);
        // Intercept DNS packets sent to 8.8.8.8:53
        if (iph->daddr == ip_addr && ntohs(udph->dest) == 53) {
            printk(KERN_DEBUG "**** Dropping %pI4 (UDP), port %d\n",
                   &(iph->daddr), ntohs(udph->dest));
            return NF_DROP;
        }
    }
    return NF_ACCEPT;
}

unsigned int printInfo(void *priv, struct sk_buff *skb,
                       const struct nf_hook_state *state)
{
    struct iphdr *iph = ip_hdr(skb);
    printk(KERN_INFO "*** Packet arrived: %pI4 --> %pI4\n",
           &(iph->saddr), &(iph->daddr));
    return NF_ACCEPT;
}

int registerFilter(void) {
    printk(KERN_INFO "Registering Netfilter hooks.\n");

    hook1.hook = printInfo;
    hook1.hooknum = NF_INET_LOCAL_IN;
    hook1.pf = PF_INET;
    hook1.priority = NF_IP_PRI_FIRST;
    nf_register_net_hook(&init_net, &hook1);

    hook2.hook = blockUDP;
    hook2.hooknum = NF_INET_POST_ROUTING;
    hook2.pf = PF_INET;
    hook2.priority = NF_IP_PRI_FIRST;
    nf_register_net_hook(&init_net, &hook2);

    return 0;
}

void removeFilter(void) {
    printk(KERN_INFO "Removing Netfilter hooks.\n");
    nf_unregister_net_hook(&init_net, &hook1);
    nf_unregister_net_hook(&init_net, &hook2);
}

module_init(registerFilter);
module_exit(removeFilter);
```

#### Step 1: Compile and insert the firewall module

```bash
make
sudo insmod seedFilter.ko
lsmod | grep seedFilter
```

#### Expected Output

```text
seedFilter             16384  0
```

#### Step 2: Test DNS query to 8.8.8.8 (Should be blocked by our kernel hook)

```bash
dig @8.8.8.8 www.example.com
```

#### Expected Output

```text
; <<>> DiG 9.16.1-Ubuntu <<>> @8.8.8.8 www.example.com
; (1 server found)
;; global options: +cmd
;; connection timed out; no servers could be reached
```

#### Step 3: Test DNS query to an alternate trusted resolver (1.1.1.1 - Should succeed)

```bash
dig @1.1.1.1 www.example.com +short
```

#### Expected Output

```text
93.184.216.34
```

#### Step 4: Check kernel syslog for drop events

```bash
dmesg | tail -n 10
```

#### Expected Output

```text
[ 1620.104210] Registering Netfilter hooks.
[ 1625.501230] **** Dropping 8.8.8.8 (UDP), port 53
[ 1630.505410] **** Dropping 8.8.8.8 (UDP), port 53
```

#### Step 5: Unload module

```bash
sudo rmmod seedFilter
```

---

#### Subtask 2: Mapping Packet Traversal Across All 5 Netfilter Hooks

> 🎯 **Mission Context:** To properly place defensive inspection logic, the engineering team must map exactly when and where incoming, routed, and locally generated packets hit the 5 Netfilter hooks.

#### Hook Registration Matrix

```c
static struct nf_hook_ops hooks[5];

int registerFilter(void) {
    int i;
    for (i = 0; i < 5; i++) {
        hooks[i].hook = printInfo;
        hooks[i].hooknum = i;
        hooks[i].pf = PF_INET;
        hooks[i].priority = NF_IP_PRI_FIRST;
        nf_register_net_hook(&init_net, &hooks[i]);
    }
    return 0;
}

void removeFilter(void) {
    int i;
    for (i = 0; i < 5; i++) {
        nf_unregister_net_hook(&init_net, &hooks[i]);
    }
}
```

#### Trigger Test

```bash
ping -c 1 8.8.8.8
dmesg | tail -n 6
```

#### Expected Output

```text
[ 1800.120] [LOCAL_OUT]   10.0.2.15 --> 8.8.8.8
[ 1800.121] [POST_ROUTING] 10.0.2.15 --> 8.8.8.8
[ 1800.145] [PRE_ROUTING]  8.8.8.8 --> 10.0.2.15
[ 1800.146] [LOCAL_IN]     8.8.8.8 --> 10.0.2.15
```

---

#### Subtask 3: Stealthing Against Ping Sweeps & Telnet Probes

> 🎯 **Mission Context:** Threat actors are conducting network discovery using ICMP echo requests and port 23 (Telnet) scans. We place drop hooks at `NF_INET_LOCAL_IN` to make the host completely silent.

#### Filter Code: Ping and Telnet Blockers

```c
unsigned int blockPing(void *priv, struct sk_buff *skb,
                       const struct nf_hook_state *state)
{
    struct iphdr *iph = ip_hdr(skb);
    struct icmphdr *icmph;

    if (iph->protocol == IPPROTO_ICMP) {
        icmph = icmp_hdr(skb);
        if (icmph->type == 8) { // ICMP Echo Request
            printk(KERN_DEBUG "*** Stealth drop ping from %pI4\n", &(iph->saddr));
            return NF_DROP;
        }
    }
    return NF_ACCEPT;
}

unsigned int blockTelnet(void *priv, struct sk_buff *skb,
                         const struct nf_hook_state *state)
{
    struct iphdr *iph = ip_hdr(skb);
    struct tcphdr *tcph;

    if (iph->protocol == IPPROTO_TCP) {
        tcph = tcp_hdr(skb);
        if (ntohs(tcph->dest) == 23) { // Telnet Port
            printk(KERN_DEBUG "*** Stealth drop telnet probe from %pI4\n", &(iph->saddr));
            return NF_DROP;
        }
    }
    return NF_ACCEPT;
}
```

#### Verification from Outside Machine `10.9.0.5` (`hostA`)

```bash
# Attach to hostA
docksh b100

# Inside hostA: Ping VM
ping -c 2 10.9.0.1
```

#### Expected Output (100% Packet Loss)

```text
PING 10.9.0.1 (10.9.0.1) 56(84) bytes of data.
--- 10.9.0.1 ping statistics ---
2 packets transmitted, 0 received, 100% packet loss, time 1024ms
```

```bash
# Inside hostA: Probe Telnet on VM
telnet 10.9.0.1
```

#### Expected Output (Connection Timed Out)

```text
Trying 10.9.0.1...
telnet: Unable to connect to remote host: Connection timed out
```

---

## Task 2: Perimeter Hardening via Stateless `iptables`

> 🎯 **Mission Context:** Now we move from the host kernel to the **Edge Gateway Router**. The router connects the hostile external world (`10.9.0.0/24`) to SecuVault's core financial database subnet (`192.168.60.0/24`). We configure stateless packet filtering to enforce strict perimeter boundaries.

---

### Task 2.A: Fortifying the Edge Router

> 🎯 **Mission Context:** Outside attackers are attempting brute-force logins directly against the gateway router. Management requires the router to answer ICMP pings for diagnostic health checks, but drop all other inbound attempts (including telnet).

#### Step 1: Open shell on the Router container

```bash
# Locate router container
dockps | grep router

# Attach to router (ID c419)
docksh c419
```

#### Step 2: Apply Rules on the Router

```bash
# Flush existing filter rules
iptables -F

# Allow incoming ping request and outgoing ping reply
iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT
iptables -A OUTPUT -p icmp --icmp-type echo-reply -j ACCEPT

# Set default policy to DROP for INPUT and OUTPUT
iptables -P OUTPUT DROP
iptables -P INPUT DROP
```

#### Step 3: Verify Router Rule Table

```bash
iptables -L -n -v
```

#### Expected Output

```text
Chain INPUT (policy DROP 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain OUTPUT (policy DROP 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 0
```

#### Step 4: Verification from External Machine `10.9.0.5` (`hostA`)

```bash
# Test 1: Ping Router (10.9.0.11) -> Must SUCCEED
ping -c 2 10.9.0.11
```

#### Expected Output

```text
PING 10.9.0.11 (10.9.0.11) 56(84) bytes of data.
64 bytes from 10.9.0.11: icmp_seq=1 ttl=64 time=0.082 ms
64 bytes from 10.9.0.11: icmp_seq=2 ttl=64 time=0.079 ms
--- 10.9.0.11 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1020ms
```

```bash
# Test 2: Telnet to Router (10.9.0.11) -> Must be DROPPED
telnet 10.9.0.11
```

#### Expected Output

```text
Trying 10.9.0.11...
telnet: Unable to connect to remote host: Connection timed out
```

#### Step 5: Reset Router Rules

```bash
iptables -F
iptables -P OUTPUT ACCEPT
iptables -P INPUT ACCEPT
```

---

### Task 2.B: Shielding the Internal Banking Subnet

> 🎯 **Mission Context:** SecuVault policy dictates that external machines must NEVER be able to map or ping internal financial nodes. However:
> 1. External hosts may ping the router.
> 2. Internal hosts must be able to ping external hosts for network testing.
> 3. All other non-conforming traffic across the perimeter must be dropped.

#### Step 1: Identify Router Network Interfaces

```bash
# Inside router shell:
ip addr
```

#### Expected Output

```text
eth0: inet 10.9.0.11/24       (External Facing Interface)
eth1: inet 192.168.60.11/24   (Internal Facing Interface)
```

#### Step 2: Apply FORWARD Rules on Router

```bash
iptables -F
iptables -P FORWARD DROP

# 1. Allow internal nodes to send ping requests out
iptables -A FORWARD -i eth1 -o eth0 -p icmp --icmp-type echo-request -j ACCEPT

# 2. Allow corresponding echo replies back into internal network
iptables -A FORWARD -i eth0 -o eth1 -p icmp --icmp-type echo-reply -j ACCEPT
```

#### Step 3: Verification Matrix

```bash
# Test 1: External host (10.9.0.5) pings Internal Node (192.168.60.5) -> Must FAIL
ping -c 2 -W 2 192.168.60.5
```

```text
PING 192.168.60.5 (192.168.60.5) 56(84) bytes of data.
--- 192.168.60.5 ping statistics ---
2 packets transmitted, 0 received, 100% packet loss, time 1024ms
```

```bash
# Test 2: External host (10.9.0.5) pings Gateway Router (10.9.0.11) -> Must SUCCEED
ping -c 2 10.9.0.11
```

```text
64 bytes from 10.9.0.11: icmp_seq=1 ttl=64 time=0.081 ms
64 bytes from 10.9.0.11: icmp_seq=2 ttl=64 time=0.078 ms
```

```bash
# Test 3: Internal Node (192.168.60.5) pings External host (10.9.0.5) -> Must SUCCEED
ping -c 2 10.9.0.5
```

```text
64 bytes from 10.9.0.5: icmp_seq=1 ttl=64 time=0.088 ms
64 bytes from 10.9.0.5: icmp_seq=2 ttl=64 time=0.084 ms
```

#### Step 4: Reset

```bash
iptables -F
iptables -P FORWARD ACCEPT
```

---

### Task 2.C: Restricting Backend Server Access

> 🎯 **Mission Context:** SecuVault's internal nodes (`.5`, `.6`, `.7`) each run administrative services. Compliance mandates:
> 1. External administrators can ONLY access Node 1 (`192.168.60.5`) on port 23 (Telnet).
> 2. Node 2 (`.6`) and Node 3 (`.7`) are strictly isolated from external access.
> 3. Internal nodes can freely access each other.
> 4. Internal nodes cannot connect out to external servers (data exfiltration mitigation).
> 5. **Constraint:** Use stateless filtering only (no conntrack).

#### Step 1: Apply Stateless TCP Rules on Router

```bash
iptables -F
iptables -P FORWARD DROP

# Inbound: Allow outside hosts to reach Telnet port 23 on 192.168.60.5
iptables -A FORWARD -i eth0 -o eth1 -p tcp -d 192.168.60.5 --dport 23 -j ACCEPT

# Outbound: Allow reply traffic from 192.168.60.5:23 back to external clients
iptables -A FORWARD -i eth1 -o eth0 -p tcp -s 192.168.60.5 --sport 23 -j ACCEPT
```

#### Step 2: Verification Tests

```bash
# Test 1: From external host (10.9.0.5), telnet to Node 1 (192.168.60.5) -> SUCCEEDS
telnet 192.168.60.5
```

```text
Trying 192.168.60.5...
Connected to 192.168.60.5.
Escape character is '^]'.
Ubuntu 20.04 LTS
hostB login: seed
Password: dees
seed@hostB:~$ exit
Connection closed by foreign host.
```

```bash
# Test 2: From external host (10.9.0.5), telnet to Node 2 (192.168.60.6) -> TIMEOUT / DROPPED
telnet 192.168.60.6
```

```text
Trying 192.168.60.6...
telnet: Unable to connect to remote host: Connection timed out
```

```bash
# Test 3: From internal node (192.168.60.5), telnet out to external hostA (10.9.0.5) -> BLOCKED
telnet 10.9.0.5
```

```text
Trying 10.9.0.5...
telnet: Unable to connect to remote host: Connection timed out
```

#### Step 3: Reset

```bash
iptables -F
iptables -P FORWARD ACCEPT
```

---

## Task 3: Stateful Firewalling & Dynamic Connection Tracking

> 🎯 **Mission Context:** While stateless rules protected Node 1, they created a major operational crisis: internal applications could not access external cloud endpoints without opening thousands of unpredictable ephemeral ports (`1024-65535`). Opening wide port ranges creates enormous security vulnerabilities. We transition SecuVault's edge router to a modern **Stateful Inspection Firewall**.

---

### Task 3.A: Dissecting Kernel Connection Tracking (`conntrack -L`)

> 🎯 **Mission Context:** Explore how the Linux kernel's `conntrack` subsystem keeps track of protocol states even for connectionless protocols like ICMP and UDP.

#### 1. ICMP Pseudo-Connection Flow

```bash
# On hostA (10.9.0.5): Send single ping to 192.168.60.5
ping -c 1 192.168.60.5

# On Router: Immediately check conntrack table
conntrack -L -p icmp
```

#### Expected Output

```text
icmp     1 29 src=10.9.0.5 dst=192.168.60.5 type=8 code=0 id=1234 src=192.168.60.5 dst=10.9.0.5 type=0 code=0 id=1234 mark=0 use=1
conntrack v1.4.5 (conntrack-tools): 1 flow entries have been shown.
```

> **Security Insight:** Although ICMP has no TCP-like handshake, `conntrack` binds the Echo Request (type 8) and Echo Reply (type 0) via the 16-bit ICMP Identifier, creating a temporary state that expires after **30 seconds**.

---

#### 2. UDP Flow Tracking

```bash
# On Node 1 (192.168.60.5): Start UDP listener
nc -lu 9090

# On hostA (10.9.0.5): Send UDP message
nc -u 192.168.60.5 9090
hello transaction
<Enter>

# On Router: Inspect conntrack table
conntrack -L -p udp
```

#### Expected Output

```text
udp      17 29 src=10.9.0.5 dst=192.168.60.5 sport=42152 dport=9090 [UNREPLIED] src=192.168.60.5 dst=10.9.0.5 sport=9090 dport=42152 mark=0 use=1
```

> **Security Insight:** Initial packet creates an `[UNREPLIED]` entry with a **30-second** timeout. As soon as the server sends a datagram back, `conntrack` marks it verified and elevates the timeout to **180 seconds**.

---

#### 3. TCP Connection State Tracking

```bash
# On Node 1 (192.168.60.5): Start TCP listener
nc -l 9090

# On hostA (10.9.0.5): Connect to TCP listener
nc 192.168.60.5 9090
hello banking session
<Enter>

# On Router: Inspect conntrack table
conntrack -L -p tcp
```

#### Expected Output

```text
tcp      6 431999 ESTABLISHED src=10.9.0.5 dst=192.168.60.5 sport=51234 dport=9090 src=192.168.60.5 dst=10.9.0.5 sport=9090 dport=51234 [ASSURED] mark=0 use=1
```

> **Security Insight:** Once the 3-way handshake completes, `conntrack` assigns the flow an `ESTABLISHED [ASSURED]` status with a **432,000-second (5-day)** lifetime, tearing it down immediately when `FIN` or `RST` packets are exchanged.

---

### Task 3.B: Deploying Stateful Policy for Dynamic Outbound Enterprise Access

> 🎯 **Mission Context:** Management authorizes internal hosts to query external payment gateways. We implement stateful rules allowing internal nodes to initiate connections anywhere, while preserving tight restrictions on inbound connections from outside.

#### Step 1: Apply Stateful Rules on Router

```bash
iptables -F
iptables -P FORWARD DROP

# 1. Automatically permit all established and related sessions in both directions
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# 2. Inbound: Allow outside hosts to initiate NEW telnet connections to 192.168.60.5 ONLY
iptables -A FORWARD -i eth0 -p tcp -d 192.168.60.5 --dport 23 --syn -m conntrack --ctstate NEW -j ACCEPT

# 3. Outbound: Allow internal nodes to initiate NEW TCP connections to ANY external service
iptables -A FORWARD -i eth1 -p tcp --syn -m conntrack --ctstate NEW -j ACCEPT
```

#### Step 2: Verification Tests

```bash
# Test 1: External host (10.9.0.5) connects to internal Node 1 telnet -> SUCCEEDS
telnet 192.168.60.5
```

```text
Connected to 192.168.60.5.
```

```bash
# Test 2: External host (10.9.0.5) connects to internal Node 2 telnet -> DROPPED
telnet 192.168.60.6
```

```text
Trying 192.168.60.6...
telnet: Unable to connect to remote host: Connection timed out
```

```bash
# Test 3: Internal Node (192.168.60.5) visits external web service on 10.9.0.1:80 -> SUCCEEDS
nc -zv 10.9.0.1 80
```

```text
Connection to 10.9.0.1 80 port [tcp/http] succeeded!
```

#### Step 3: Reset

```bash
iptables -F
iptables -P FORWARD ACCEPT
```

---

## Task 4: Throttling Denial-of-Service Attacks (`-m limit`)

> 🎯 **Mission Context:** A disgruntled former partner on the external network launches a Ping-of-Death volumetric ICMP flood against SecuVault's database. We deploy a token-bucket rate limiter (`-m limit`) on the gateway router to absorb the attack.

### Step 1: Configure Token Bucket Rate Limiting on Router

```bash
iptables -F
iptables -P FORWARD ACCEPT

# Allow up to 10 packets per minute, with an initial burst tolerance of 5 packets
iptables -A FORWARD -s 10.9.0.5 -m limit --limit 10/minute --limit-burst 5 -j ACCEPT

# Crucial: Drop all excessive packets that overflow the token bucket
iptables -A FORWARD -s 10.9.0.5 -j DROP
```

### Step 2: Launch Flood Test from `10.9.0.5` (`hostA`)

```bash
ping 192.168.60.5
```

#### Expected Output

```text
64 bytes from 192.168.60.5: icmp_seq=1 ttl=63 time=0.182 ms    <-- Token bucket burst 1
64 bytes from 192.168.60.5: icmp_seq=2 ttl=63 time=0.174 ms    <-- Token bucket burst 2
64 bytes from 192.168.60.5: icmp_seq=3 ttl=63 time=0.171 ms    <-- Token bucket burst 3
64 bytes from 192.168.60.5: icmp_seq=4 ttl=63 time=0.169 ms    <-- Token bucket burst 4
64 bytes from 192.168.60.5: icmp_seq=5 ttl=63 time=0.175 ms    <-- Token bucket burst 5 (Bucket empty)
64 bytes from 192.168.60.5: icmp_seq=11 ttl=63 time=0.180 ms   <-- Exactly 6 seconds later (token refilled)
64 bytes from 192.168.60.5: icmp_seq=17 ttl=63 time=0.178 ms   <-- Exactly 6 seconds later
```

### Step 3: Why the Second Rule (`DROP`) is Mandatory

If the second rule is omitted:
```bash
iptables -D FORWARD 2
```
Packets that exceed the rate limit fail Rule 1, fall through the chain, and are accepted by the default `ACCEPT` policy. Thus, the rate limit is completely nullified without the explicit `DROP` rule.

#### Reset

```bash
iptables -F
```

---

## Task 5: High-Availability Load Balancing for Banking Nodes (`-m statistic`)

> 🎯 **Mission Context:** Month-end financial settlements produce massive transaction spikes. To prevent single-server crashes, we configure the edge router as a Layer-4 Load Balancer, distributing UDP transaction traffic across all three backend nodes (`.5`, `.6`, `.7`).

### Preparation: Start UDP Service Listeners on All 3 Banking Nodes

```bash
# Terminal on Node 1 (192.168.60.5):
nc -luk 8080

# Terminal on Node 2 (192.168.60.6):
nc -luk 8080

# Terminal on Node 3 (192.168.60.7):
nc -luk 8080
```

---

### Task 5.A: Round-Robin Distribution (`nth` Mode)

> 🎯 **Mathematical Logic:**
> - Rule 1 matches every 3rd packet ($1/3 = 33.3\%$) and DNATs to Node 1 (`.5`).
> - Of the remaining 2 packets, Rule 2 matches every 2nd packet ($1/2 \times 2/3 = 33.3\%$) and DNATs to Node 2 (`.6`).
> - The final rule captures the remainder ($100\% \times 1/3 = 33.3\%$) and DNATs to Node 3 (`.7`).

#### Apply Round-Robin DNAT Rules on Router

```bash
iptables -t nat -F PREROUTING

# Rule 1: 1 in 3 packets -> 192.168.60.5
iptables -t nat -A PREROUTING -p udp --dport 8080 \
         -m statistic --mode nth --every 3 --packet 0 \
         -j DNAT --to-destination 192.168.60.5:8080

# Rule 2: 1 in 2 remaining packets -> 192.168.60.6
iptables -t nat -A PREROUTING -p udp --dport 8080 \
         -m statistic --mode nth --every 2 --packet 0 \
         -j DNAT --to-destination 192.168.60.6:8080

# Rule 3: Remaining packet -> 192.168.60.7
iptables -t nat -A PREROUTING -p udp --dport 8080 \
         -j DNAT --to-destination 192.168.60.7:8080
```

#### Test from External Client `10.9.0.5` (`hostA`)

```bash
for i in {1..6}; do
    echo "Transaction Packet $i" | nc -u -w 1 10.9.0.11 8080
done
```

#### Verified Distribution Across Backend Nodes
- **Node 1 (`.5`) receives:** `Transaction Packet 1`, `Transaction Packet 4`
- **Node 2 (`.6`) receives:** `Transaction Packet 2`, `Transaction Packet 5`
- **Node 3 (`.7`) receives:** `Transaction Packet 3`, `Transaction Packet 6`

---

### Task 5.B: Probabilistic Distribution (`random` Mode)

> 🎯 **Mathematical Logic:**
> - Rule 1 executes with probability $P_1 = 0.3333333333$ ($33.3\%$) -> Node 1.
> - Remaining traffic reaches Rule 2 ($66.7\%$). To obtain $33.3\%$ of the original total, Rule 2 must match with probability $P_2 = 0.50$ ($50\% \times 66.7\% = 33.3\%$) -> Node 2.
> - Rule 3 catches all remaining traffic ($100\%$) -> Node 3.

#### Apply Probabilistic Rules on Router

```bash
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

#### Test from External Client `10.9.0.5` (`hostA`)

```bash
for i in {1..30}; do
    echo "Tx $i" | nc -u -w 1 10.9.0.11 8080
done
```

#### Verified Distribution
Over 30 transaction messages, each node receives approximately 10 packets ($\approx 33.3\%$).

#### Final Cleanup on Router

```bash
iptables -t nat -F
iptables -t filter -F
iptables -P INPUT ACCEPT
iptables -P FORWARD ACCEPT
iptables -P OUTPUT ACCEPT
```

---

## Lab Report Deliverables & Official Analysis

### Q1: Architectural Tradeoffs: Stateless vs. Stateful Firewalls (Task 3.B)
- **Stateless Defenses:**
  - Fast execution because decisions are made strictly on per-packet header fields (IP, Port, Flags).
  - Incapable of distinguishing legitimate reply packets from spoofed packets targeting high ephemeral ports.
  - Requires opening wide port ranges (`1024-65535`), resulting in high risk of scanning and penetration.
- **Stateful Defenses:**
  - Maintains deep context in memory via `conntrack`.
  - Automatically matches dynamically negotiated return traffic without requiring open ports.
  - Mitigates port scans and spoofed TCP packets; provides complete enterprise perimeter security.

### Q2: Why is the secondary `DROP` rule essential in Rate Limiting (Task 4)?
- The `-m limit` module matches packets that fall **within** the token rate.
- Once the token bucket is exhausted, overflowing packets **bypass** that rule.
- Without a following `DROP` rule, those overflow packets proceed down the chain and are accepted by the default policy, defeating the rate limiter.

### Q3: Why does Round-Robin Load Balancing require cascading `nth` values (Task 5.A)?
- The packet matching process is sequential.
- When Rule 1 matches $1/3$ of total traffic, only $2/3$ remains for Rule 2.
- To take half of that remainder (yielding an equal $1/3$ of original volume), Rule 2 must set `--every 2`.
- The final rule captures the rest, guaranteeing exact $1:1:1$ distribution across all servers.
