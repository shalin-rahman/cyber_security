# SEED Labs: Firewall Exploration Lab Guide (Interactive Mission & Plain-English Story Briefing)

**Course Reference:** Computer & Internet Security / Network Security (SEED Labs)  
**Lab Manual Reference:** [Web_Firewall.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Web_Firewall.pdf)  
**Target Environment:** SEED Ubuntu 20.04 VM (`seed` / `dees`)  
**Network Topology:** External DMZ `10.9.0.0/24` (VM/Attacker `10.9.0.1`, HostA `10.9.0.5`), Edge Gateway Router `10.9.0.11`/`192.168.60.11`, Internal Secure Subnet `192.168.60.0/24` (`192.168.60.5`, `192.168.60.6`, `192.168.60.7`)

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

## 📚 Technical Dictionary: Understanding the Technology in Plain Words

Before running commands, let's break down the essential concepts in simple, human terms:

### 1. Firewall Basics

- **Firewall:** Think of a firewall as an armed security guard stationed at the building doorway. Every piece of network data (a packet) must show its credentials. The guard either stamps it approved (`ACCEPT`) or tosses it into the shredder (`DROP`).
- **Stateless Packet Filter:** A security guard who has total amnesia. Every time a packet arrives, the guard looks strictly at its outside label (source address, destination address, port number). Because the guard cannot remember who just left the building 2 seconds ago, they have no idea if an incoming packet is a legitimate reply or an attacker's probe.
- **Stateful Packet Inspection (SPI):** A security guard with a notepad (the `conntrack` table). When someone leaves the building to make a phone call or query a server, the guard writes their name down. When the answer comes back, the guard checks their notes and lets it right back in (`ESTABLISHED`), while turning away uninvited strangers at the door.
- **Default Deny (Whitelist):** The golden rule of network security: *"Lock all the doors by default; open only the doors we have an explicit reason to unlock."* If a packet doesn't match an approved rule, it gets dropped immediately.
- **DNAT (Destination Network Address Translation):** The receptionist technique. An outsider sends a letter to the building's main public address (`10.9.0.11:8080`). The router intercepts it, crosses off the router's address, writes the internal private address of one of our backend servers (`192.168.60.5:8080`), and delivers it internally.
- **Token Bucket Rate Limiting:** Imagine an office water cooler. Water drips into the cooler at a steady pace (e.g., 10 drops per minute). A small cup (the burst limit) can catch up to 5 drops at once. If someone tries to drink 100 drops in 2 seconds, they get the 5 drops in the cup, and the rest spills onto the floor and is wasted. This prevents attackers from drowning our network with floods of traffic.

---

### 2. Linux Kernel & Netfilter

```
                       [ Incoming Packet ]
                                |
                                v
                     +--------------------+
                     | NF_INET_PRE_ROUTING |  <-- 1. Just entered the network card
                     +---------+----------+
                               |
                               v
                     [ Routing Decision ]
                               |
        +----------------------+----------------------+
        | (Destined for Local Machine)                | (Passing Through to Another Host)
        v                                             v
+--------------------+                       +--------------------+
|  NF_INET_LOCAL_IN  |                       |  NF_INET_FORWARD   |  <-- 3. Router passing packet across subnets
+---------+----------+                       +---------+----------+
        |                                             |
        v                                             |
[ Local Process / App ]                               |
        |                                             |
        v                                             |
+--------------------+                                |
| NF_INET_LOCAL_OUT  |  <-- 4. Local app sent packet  |
+---------+----------+                                |
        |                                             |
        v                                             |
[ Routing Decision ]                                  |
        |                                             |
        +----------------------+----------------------+
                               |
                               v
                     +--------------------+
                     | NF_INET_POST_ROUTING|  <-- 5. Final checkpoint before leaving wire
                     +---------+----------+
                               |
                               v
                       [ Outgoing Wire ]
```

- **Kernel Space vs. User Space:** Normal applications (like web browsers, python scripts, or text editors) run in **User Space**—they have restricted rights and can't touch network hardware directly. The core operating system runs in **Kernel Space** (Ring 0), where CPU, memory, and network cards are controlled. Firewalls run in Kernel Space because checking packets has to happen at lightning speed.
- **LKM (Loadable Kernel Module):** Instead of rewriting and recompiling the entire Linux operating system every time we want a new feature, Linux lets us compile a small C plugin (a `.ko` file) and slip it directly into the running kernel with `insmod`.
- **Netfilter:** The built-in framework inside the Linux kernel that provides 5 strategic inspection checkpoints (called **hooks**) along the packet pipeline. We can attach custom C functions to any hook to inspect, change, or drop packets.
- **Socket Buffer (`skb`):** The physical memory envelope that holds a network packet as it moves through the Linux kernel. It contains pointers to the IP header, TCP/UDP headers, and the payload.
- **`printk()` & `dmesg`:** In kernel space, you can't use regular `printf()` because there is no terminal attached to the kernel. Instead, kernel code writes to an internal diary called the kernel ring buffer using `printk()`. You view this diary from your normal terminal by running `dmesg`.

---

### 3. `iptables` Rulebooks

- **`iptables`:** The familiar command-line tool that lets system administrators tell the Netfilter kernel engine what rules to enforce.
- **Tables:** Different drawers for different tools:
  - `filter` table: The security drawer (deciding whether packets are allowed in or out).
  - `nat` table: The address translation drawer (redirecting ports, load balancing, changing IP addresses).
  - `mangle` table: The packet editing drawer (tweaking packet headers, TTL, etc.).
- **Chains:** The checkpoints matching Netfilter hooks: `INPUT` (coming into this host), `OUTPUT` (leaving this host), and `FORWARD` (passing through this host to another destination).
- **Target (`-j`):** What to do when a packet matches: `ACCEPT` (let it through), `DROP` (silently kill it), or `DNAT` (forward it to another IP/port).
- **Connection States:**
  - `NEW`: The very first handshake packet starting a new conversation.
  - `ESTABLISHED`: A packet belonging to an ongoing conversation that both sides have already agreed to.
  - `RELATED`: A spin-off conversation related to an existing one (like FTP data transfers).
  - `INVALID`: Garbage packets or packets that violate protocol rules.

---

## 📋 Quick Copy Command Cheatsheet

> [!TIP]
> Click the **Copy** button on the top-right of any command block.  
> **Default VM Credentials:** Username `seed`, Password `dees`.  
> **Key Aliases in SEED VM:** `dcbuild`, `dcup`, `dcdown`, `dockps`, `docksh <id>`.

---

## Task 0: Perimeter Bringup & Container Topology

### Step 1: Launching SecuVault's simulated corporate network

> **Context:**  
> Before we write any defensive rules, we need our virtual company computers turned on and wired up. We navigate into our lab folder and tell Docker Compose to build and start our network nodes in the background. Think of this as powering up the server racks in SecuVault's data center: one router, one external branch host, and three internal banking servers.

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

> 📌 **What this tells us:** All four containers built cleanly and are now running quietly in the background.

---

### Step 2: Taking roll call and grabbing container IDs

> **Context:**  
> We need to verify that all machines are alive and get their short container IDs so we can jump inside their command terminals whenever needed. We run our handy `dockps` alias.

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

> 📌 **What this tells us:** We have `hostA` at `10.9.0.5` representing the outside branch, our three internal hosts (`hostB`, `hostC`, etc.), and our `seed-router` at short ID `c419`. Whenever you want to step into the router's shoes, just type `docksh c419`.

---

## Task 1: Deep Kernel Defense (LKM & Netfilter)

---

### Task 1.A: Building Your First Kernel Sensor (`hello.c`)

### Step 1: Compiling code for the Linux kernel

> **Context:**  
> Before writing complex packet-dropping code, we need to prove our development environment can compile code meant for the deepest layer of Linux: Kernel Space. Normal user-space programs use standard C libraries, but kernel modules must link against the active kernel headers. We run `make` to compile `hello.c` into a kernel module binary (`hello.ko`).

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

> 📌 **What this tells us:** The kernel build system generated `hello.ko` without errors.

---

### Step 2: Inspecting our module's passport

> **Context:**  
> The Linux kernel is extremely protective. If you try to load a module that was compiled for a different kernel version, the kernel will reject it instantly. We run `modinfo` to inspect our `.ko` file's metadata and confirm it matches our running kernel version.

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

> 📌 **What this tells us:** The `vermagic` string confirms full compatibility with our 5.4.0 Ubuntu kernel.

---

### Step 3: Injecting our code into the living kernel

> **Context:**  
> Now we take the leap into Ring 0. We use `sudo insmod` to load `hello.ko` into the active Linux kernel, then use `lsmod` to confirm that the operating system recognizes our new module.

```bash
sudo insmod hello.ko
lsmod | grep hello
```

#### Expected Output

```text
hello                  16384  0
```

> 📌 **What this tells us:** Our custom code is now living inside privileged kernel memory!

---

### Step 4: Reading the kernel's diary

> **Context:**  
> Because our kernel code cannot print directly to our terminal screen, its `printk()` message was saved in the kernel's internal log buffer. We use `dmesg` to check the latest messages and confirm our module greeted the system.

```bash
dmesg | tail -n 5
```

#### Expected Output

```text
[ 1425.321890] Hello World!
```

> 📌 **What this tells us:** Our initialization function executed cleanly and logged its arrival.

---

### Step 5: Unloading our code cleanly

> **Context:**  
> Good engineers always clean up after themselves. We remove our module from kernel memory using `rmmod` and check `dmesg` to verify our cleanup function said goodbye.

```bash
sudo rmmod hello
dmesg | tail -n 5
```

#### Expected Output

```text
[ 1425.321890] Hello World!
[ 1460.812450] Bye-bye World!.
```

> 📌 **What this tells us:** The module was cleanly unloaded and released all allocated resources.

---

### Task 1.B: Intercepting Network Flows with Netfilter

---

#### Subtask 1: Neutralizing Covert DNS Exfiltration to 8.8.8.8

### Step 1: Compiling and inserting our Netfilter packet interceptor

> **Context:**  
> Threat intelligence alerted us that an infected machine inside our network is attempting to leak confidential transaction logs via covert UDP packets targeting Google's public DNS server (`8.8.8.8:53`). We compile and insert `seedFilter.c`. Inside this module, our function `blockUDP` is hooked directly onto `NF_INET_POST_ROUTING`. Every packet about to leave the computer will pass through our inspection function.

```bash
make
sudo insmod seedFilter.ko
lsmod | grep seedFilter
```

#### Expected Output

```text
seedFilter             16384  0
```

> 📌 **What this tells us:** The packet interceptor is armed and actively watching all outgoing network traffic.

---

### Step 2: Simulating the malware's DNS exfiltration attempt

> **Context:**  
> Let's test our defense. We deliberately send a DNS query to `8.8.8.8` using `dig`. If our firewall hook works, our code will spot the destination `8.8.8.8` on UDP port `53`, return `NF_DROP`, and shred the packet before it touches the wire.

```bash
dig @8.8.8.8 www.example.com
```

#### Expected Output (Connection Timed Out)

```text
; <<>> DiG 9.16.1-Ubuntu <<>> @8.8.8.8 www.example.com
; (1 server found)
;; global options: +cmd
;; connection timed out; no servers could be reached
```

> 📌 **What this tells us:** The query never left the box! It timed out because our kernel hook silently dropped it.

---

### Step 3: Making sure we didn't break legitimate DNS traffic

> **Context:**  
> A bad firewall breaks everything; a good firewall only breaks the bad stuff. We test a query to Cloudflare's trusted resolver (`1.1.1.1`). Because the destination IP is not `8.8.8.8`, our hook function must return `NF_ACCEPT` and let the packet pass normally.

```bash
dig @1.1.1.1 www.example.com +short
```

#### Expected Output (Success)

```text
93.184.216.34
```

> 📌 **What this tells us:** Legitimate DNS queries resolve in milliseconds. Our hook is selective and precise.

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

> 📌 **What this tells us:** The drop events are logged with timestamp and destination port, providing audit evidence.

---

### Step 5: Removing the packet filter module

> **Context:**  
> We unload the module so we have a clean slate for the next experiment. Note that `removeFilter()` unregisters both hooks with `nf_unregister_net_hook()`.

```bash
sudo rmmod seedFilter
```

---

#### Subtask 2: Mapping Packet Traversal Across All 5 Netfilter Hooks

### Step 1: Firing a probe packet to observe all 5 checkpoints

> **Context:**  
> We have modified our module so that our diagnostic logger `printInfo` is registered at all 5 Netfilter hooks simultaneously. Now we send a single ping packet to `8.8.8.8` to watch the packet journey through the operating system in real time.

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

> 📌 **What this tells us:**  
> Look closely at the sequence:
> 1. Our outgoing ping originates on this machine, hitting `LOCAL_OUT`, then passing through `POST_ROUTING` onto the wire.
> 2. The reply comes back from the Internet, enters through `PRE_ROUTING`, and because it is addressed to us, enters `LOCAL_IN`.
> 3. The `FORWARD` hook was never triggered because this machine was the endpoint, not a router passing traffic to someone else!

---

#### Subtask 3: Making the Server Invisible to Scanners (Ping & Telnet)

### Step 1: Testing ping stealth from the outside machine (`hostA`)

> **Context:**  
> Adversaries on the external network are running reconnaissance ping sweeps. We register `blockPing` onto `NF_INET_LOCAL_IN` to drop all incoming ICMP Echo Requests (`type == 8`). We log into `hostA` at `10.9.0.5` and attempt to ping our server at `10.9.0.1`.

```bash
# Inside hostA (10.9.0.5):
ping -c 2 10.9.0.1
```

#### Expected Output (100% Packet Loss)

```text
PING 10.9.0.1 (10.9.0.1) 56(84) bytes of data.
--- 10.9.0.1 ping statistics ---
2 packets transmitted, 0 received, 100% packet loss, time 1024ms
```

> 📌 **What this tells us:** Our server refused to answer. To the outside scanner, the IP appears completely dead and unoccupied.

---

### Step 2: Testing telnet stealth from the outside machine (`hostA`)

> **Context:**  
> Attackers next try to probe port 23 to see if an administrative Telnet service is listening. Our `blockTelnet` function checks if the packet is TCP and targeted at port 23, dropping it on the spot. We run `telnet` from `hostA` to see what the attacker experiences.

```bash
# Inside hostA (10.9.0.5):
telnet 10.9.0.1
```

#### Expected Output (Connection Timed Out)

```text
Trying 10.9.0.1...
telnet: Unable to connect to remote host: Connection timed out
```

> 📌 **What this tells us:** The TCP handshake never finished. Because the SYN packet was silently dropped, the client sat waiting until it timed out.

---

## Task 2: Perimeter Hardening via Stateless `iptables`

---

### Task 2.A: Fortifying the Edge Router

### Step 1: Connecting to our Edge Router's console

> **Context:**  
> We now leave the single-host level and take charge of SecuVault's gateway router. The router connects the public DMZ to our backend vaults. We jump into the router's command line using `docksh c419`.

```bash
docksh c419
```

---

### Step 2: Setting a strict Default Deny policy on the Router

> **Context:**  
> Management wants the router to answer health-check pings so network monitoring tools know the gateway is alive, but all other incoming connection attempts must be blocked. We flush any old rules, permit ping requests and replies, and set the default policy on both `INPUT` and `OUTPUT` to `DROP`.

```bash
iptables -F
iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT
iptables -A OUTPUT -p icmp --icmp-type echo-reply -j ACCEPT
iptables -P OUTPUT DROP
iptables -P INPUT DROP
```

---

### Step 3: Checking the router's active rule table

> **Context:**  
> Let's inspect the router's active rulebook to verify that the doors are locked.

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

> 📌 **What this tells us:** Notice `policy DROP` on both chains. Only packets matching the explicit ICMP rules can survive.

---

### Step 4: Probing the router from the outside host (`hostA`)

> **Context:**  
> From our outside computer at `10.9.0.5`, we test both ping and telnet against the router (`10.9.0.11`). Ping should succeed in less than 1 millisecond, but telnet must be blocked.

```bash
# Ping the router -> Must SUCCEED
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
# Telnet to the router -> Must be BLOCKED
telnet 10.9.0.11
```

#### Expected Output

```text
Trying 10.9.0.11...
telnet: Unable to connect to remote host: Connection timed out
```

> 📌 **What this tells us:** Our router answers diagnostic pings cheerfully, but any attempt to connect to its management services is silently dropped.

---

### Step 5: Resetting router rules for the next task

> **Context:**  
> We reset the filter table back to an open state so rules from Task 2.A don't interfere with our upcoming tasks.

```bash
iptables -F
iptables -P OUTPUT ACCEPT
iptables -P INPUT ACCEPT
```

---

### Task 2.B: Shielding the Internal Banking Subnet

### Step 1: Mapping the router's two network cards

> **Context:**  
> Because the router sits between two networks, it has two network interfaces. We run `ip addr` to identify which interface faces the public side and which faces our internal banking vaults.

```bash
ip addr
```

#### Expected Output

```text
eth0: inet 10.9.0.11/24       (External Facing Interface)
eth1: inet 192.168.60.11/24   (Internal Facing Interface)
```

> 📌 **What this tells us:** `eth0` is our external doorway, and `eth1` is our internal doorway.

---

### Step 2: Applying directional rules on the `FORWARD` chain

> **Context:**  
> We need to protect the internal banking subnet (`192.168.60.0/24`). Outside hosts must NEVER be able to ping our internal database servers, but internal operators must be able to ping outside hosts. Because this traffic passes *through* the router, we enforce this on the `FORWARD` chain. We set the default policy to `DROP`, allow pings leaving `eth1` toward `eth0`, and allow the replies back from `eth0` into `eth1`.

```bash
iptables -F
iptables -P FORWARD DROP
iptables -A FORWARD -i eth1 -o eth0 -p icmp --icmp-type echo-request -j ACCEPT
iptables -A FORWARD -i eth0 -o eth1 -p icmp --icmp-type echo-reply -j ACCEPT
```

---

### Step 3: Running the 3-point verification test

> **Context:**  
> We run three distinct tests to verify our perimeter boundary:
> 1. Outside host (`10.9.0.5`) tries to ping internal database (`192.168.60.5`) $\rightarrow$ **Must FAIL (100% loss)**.
> 2. Outside host tries to ping the gateway router (`10.9.0.11`) $\rightarrow$ **Must SUCCEED**.
> 3. Internal database pings the outside host $\rightarrow$ **Must SUCCEED**.

```bash
# Test 1: Outside host pings internal server -> FAILS
ping -c 2 -W 2 192.168.60.5
```

```text
PING 192.168.60.5 (192.168.60.5) 56(84) bytes of data.
--- 192.168.60.5 ping statistics ---
2 packets transmitted, 0 received, 100% packet loss, time 1024ms
```

```bash
# Test 2: Outside host pings router -> SUCCEEDS
ping -c 2 10.9.0.11
```

```text
64 bytes from 10.9.0.11: icmp_seq=1 ttl=64 time=0.081 ms
64 bytes from 10.9.0.11: icmp_seq=2 ttl=64 time=0.078 ms
```

```bash
# Test 3: Internal server pings outside host -> SUCCEEDS
ping -c 2 10.9.0.5
```

```text
64 bytes from 10.9.0.5: icmp_seq=1 ttl=64 time=0.088 ms
64 bytes from 10.9.0.5: icmp_seq=2 ttl=64 time=0.084 ms
```

> 📌 **What this tells us:** Our internal banking nodes are completely invisible to outside ping scanners, while our internal administrators retain full outbound diagnostic capability.

#### Step 4: Resetting the forward table

```bash
iptables -F
iptables -P FORWARD ACCEPT
```

---

### Task 2.C: Restricting Backend Server Access

### Step 1: Enforcing stateless server isolation

> **Context:**  
> SecuVault compliance requires that external administrators can only access Telnet on Node 1 (`192.168.60.5:23`). Node 2 (`.6`) and Node 3 (`.7`) must be unreachable from the outside. Furthermore, internal machines must be blocked from initiating connections to external servers to prevent data exfiltration. Because connection tracking is forbidden in this task, we manually build two symmetric stateless rules: one for requests heading to port 23, and one for replies returning from port 23.

```bash
iptables -F
iptables -P FORWARD DROP

# Inbound: Allow outside packets to reach Node 1 on port 23
iptables -A FORWARD -i eth0 -o eth1 -p tcp -d 192.168.60.5 --dport 23 -j ACCEPT

# Outbound: Allow reply packets leaving Node 1 from port 23
iptables -A FORWARD -i eth1 -o eth0 -p tcp -s 192.168.60.5 --sport 23 -j ACCEPT
```

---

### Step 2: Testing server isolation from both sides

> **Context:**  
> We verify our isolation policy:
> 1. Outside host connects to Node 1 (`.5`) $\rightarrow$ **Succeeds**.
> 2. Outside host connects to Node 2 (`.6`) $\rightarrow$ **Blocked**.
> 3. Internal host tries to initiate an outbound telnet session $\rightarrow$ **Blocked**.

```bash
# Test 1: From outside, telnet into Node 1 (192.168.60.5) -> SUCCEEDS
telnet 192.168.60.5
```

```text
Trying 192.168.60.5...
Connected to 192.168.60.5.
Ubuntu 20.04 LTS
hostB login: seed
Password: dees
seed@hostB:~$ exit
Connection closed by foreign host.
```

```bash
# Test 2: From outside, telnet into Node 2 (192.168.60.6) -> BLOCKED
telnet 192.168.60.6
```

```text
Trying 192.168.60.6...
telnet: Unable to connect to remote host: Connection timed out
```

```bash
# Test 3: From internal node, telnet out to hostA (10.9.0.5) -> BLOCKED
telnet 10.9.0.5
```

```text
Trying 10.9.0.5...
telnet: Unable to connect to remote host: Connection timed out
```

> 📌 **What this tells us:** Only the designated administrative server can be reached, while the other servers remain dark and data exfiltration is blocked.

#### Step 3: Reset

```bash
iptables -F
iptables -P FORWARD ACCEPT
```

---

## Task 3: Stateful Firewalling & Dynamic Connection Tracking

---

### Task 3.A: Spying on Linux Connection Memory (`conntrack -L`)

### 1. The ICMP Experiment: How the kernel fakes a connection

> **Context:**  
> ICMP has no connection handshake. How does the kernel track it? We send a single ping across the router and immediately dump the `conntrack` table to see what the kernel recorded.

```bash
# On hostA (10.9.0.5):
ping -c 1 192.168.60.5

# On Router:
conntrack -L -p icmp
```

#### Expected Output

```text
icmp     1 29 src=10.9.0.5 dst=192.168.60.5 type=8 code=0 id=1234 src=192.168.60.5 dst=10.9.0.5 type=0 code=0 id=1234 mark=0 use=1
conntrack v1.4.5 (conntrack-tools): 1 flow entries have been shown.
```

> 📌 **What this tells us:** The kernel matched the outgoing request (`type=8`) with the expected reply (`type=0`) using the ICMP `id=1234`. It keeps this temporary state alive for **30 seconds**.

---

### 2. The UDP Experiment: From unreplied to confirmed

> **Context:**  
> UDP is connectionless. When an initial datagram passes through, what does `conntrack` do? We start a UDP listener with `nc -lu 9090`, send a message, and inspect the table.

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

#### Expected Output

```text
udp      17 29 src=10.9.0.5 dst=192.168.60.5 sport=42152 dport=9090 [UNREPLIED] src=192.168.60.5 dst=10.9.0.5 sport=9090 dport=42152 mark=0 use=1
```

> 📌 **What this tells us:** Because only one side has spoken, the entry is labeled `[UNREPLIED]` with a short **30-second** lifetime. Once the server sends a response back, the state becomes verified and the timer extends to **180 seconds**.

---

### 3. The TCP Experiment: Full state tracking

> **Context:**  
> TCP has a formal 3-way handshake. We establish a connection with `nc` and inspect the table.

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

#### Expected Output

```text
tcp      6 431999 ESTABLISHED src=10.9.0.5 dst=192.168.60.5 sport=51234 dport=9090 src=192.168.60.5 dst=10.9.0.5 sport=9090 dport=51234 [ASSURED] mark=0 use=1
```

> 📌 **What this tells us:** Once the 3-way handshake finishes, the flow is marked `ESTABLISHED [ASSURED]` with a **5-day (432,000 second)** lifetime. As soon as the session closes with `FIN` or `RST`, `conntrack` immediately cleans it up.

---

### Task 3.B: Deploying Stateful Firewall Rules

### Step 1: Upgrading SecuVault's perimeter with connection tracking

> **Context:**  
> In Task 2.C, our stateless rules prevented internal nodes from visiting external web services because we couldn't predict which ephemeral ports would be used for return traffic. Now, with stateful inspection, we can solve this cleanly:
> 1. Any packet belonging to an already `ESTABLISHED` or `RELATED` conversation is automatically permitted through.
> 2. External clients can only initiate `NEW` connections to Node 1 on port 23.
> 3. Internal clients can initiate `NEW` connections to ANY external service. The firewall will automatically remember the session and permit the replies back in!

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

---

### Step 2: Testing the stateful power

> **Context:**  
> Let's test the new superpowers:
> 1. Outside host telnets to Node 1 $\rightarrow$ **Succeeds**.
> 2. Outside host telnets to Node 2 $\rightarrow$ **Blocked**.
> 3. Internal host probes an external web service on port 80 $\rightarrow$ **Succeeds!**

```bash
# Test 1: Outside host connects to Node 1 -> SUCCEEDS
telnet 192.168.60.5
```

```text
Connected to 192.168.60.5.
```

```bash
# Test 2: Outside host connects to Node 2 -> BLOCKED
telnet 192.168.60.6
```

```text
Trying 192.168.60.6...
telnet: Unable to connect to remote host: Connection timed out
```

```bash
# Test 3: Internal host queries external web service (10.9.0.1:80) -> SUCCEEDS
nc -zv 10.9.0.1 80
```

```text
Connection to 10.9.0.1 80 port [tcp/http] succeeded!
```

> 📌 **What this tells us:** Stateful inspection eliminated the return-traffic headache completely. Internal clients can browse anywhere, while outside adversaries remain locked out.

#### Step 3: Cleanup

```bash
iptables -F
iptables -P FORWARD ACCEPT
```

---

## Task 4: Throttling Denial-of-Service Attacks (`-m limit`)

### Step 1: Setting up the token bucket rate limiter on the Router

> **Context:**  
> An attacker on the external network (`10.9.0.5`) starts flooding our internal database with thousands of ping packets per minute to exhaust router CPU and choke network bandwidth. We configure token-bucket rate limiting on the router: allow an average of 10 packets per minute, tolerate a burst of 5 packets, and immediately drop everything else.

```bash
iptables -F
iptables -P FORWARD ACCEPT

# Rule 1: Allow packets matching the rate limit (10/min, burst 5)
iptables -A FORWARD -s 10.9.0.5 -m limit --limit 10/minute --limit-burst 5 -j ACCEPT

# Rule 2: Crucial - Drop all packets that exceed the rate limit
iptables -A FORWARD -s 10.9.0.5 -j DROP
```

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

> 📌 **What this tells us:** The rate limiter perfectly absorbed the initial burst and throttled the flood down to exactly 1 packet every 6 seconds.

---

### Step 3: What happens if you forget the `DROP` rule?

> **Context:**  
> If we delete Rule 2 (`iptables -D FORWARD 2`), what happens? When a flood exceeds the limit, it fails Rule 1, skips down the chain, and hits the default `ACCEPT` policy. Without the second `DROP` rule, **no packets are ever throttled!** Rule 2 is the essential hammer that drops the overflow.

#### Cleanup

```bash
iptables -F
```

---

## Task 5: High-Availability Load Balancing for Banking Nodes (`-m statistic`)

### Preparation: Starting UDP listeners on all 3 backend servers

> **Context:**  
> Month-end transaction volume is surging. Instead of letting Node 1 crash under the weight, we configure the router as a Layer-4 Load Balancer to spread incoming UDP transactions on port 8080 evenly across all 3 backend servers. We first open listeners on all 3 servers.

```bash
# On Node 1 (192.168.60.5):
nc -luk 8080

# On Node 2 (192.168.60.6):
nc -luk 8080

# On Node 3 (192.168.60.7):
nc -luk 8080
```

---

### Task 5.A: Round-Robin Load Balancing (`nth` Mode)

### Step 1: Configuring the cascading round-robin rules on the Router

> **Context:**  
> We use the `statistic` module in `nth` mode. Rules in `iptables` execute sequentially from top to bottom. To achieve an equal 1:1:1 split, we must use cascading math:
> - **Rule 1:** Matches every 3rd packet (`--every 3 --packet 0`). It takes $1/3$ ($33.3\%$) of all incoming traffic and forwards it to Node 1 (`192.168.60.5`).
> - **Rule 2:** Only the remaining $2/3$ of packets reach this rule. To give Node 2 an equal share, Rule 2 matches every 2nd packet (`--every 2 --packet 0`). That takes half of the remaining $2/3$, which equals $1/3$ ($33.3\%$) of total traffic $\rightarrow$ forwarded to Node 2 (`192.168.60.6`).
> - **Rule 3:** The remaining $1/3$ falls into the catch-all rule and is forwarded to Node 3 (`192.168.60.7`).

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

---

### Step 2: Firing test packets from the outside host (`hostA`)

> **Context:**  
> We fire 6 numbered UDP packets toward the router's public IP at `10.9.0.11:8080`.

```bash
for i in {1..6}; do
    echo "Transaction Packet $i" | nc -u -w 1 10.9.0.11 8080
done
```

#### Expected Distribution on the Backend Servers
- **Node 1 (`.5`) console displays:** `Transaction Packet 1`, `Transaction Packet 4`
- **Node 2 (`.6`) console displays:** `Transaction Packet 2`, `Transaction Packet 5`
- **Node 3 (`.7`) console displays:** `Transaction Packet 3`, `Transaction Packet 6`

> 📌 **What this tells us:** Perfect round-robin rotation! Packets are distributed in exact 1-2-3 sequence.

---

### Task 5.B: Probabilistic Load Balancing (`random` Mode)

### Step 1: Configuring probabilistic load balancing on the Router

> **Context:**  
> What if we want random distribution instead of strict round-robin? We use `random` mode with probability math:
> - **Rule 1:** Matches with probability $P_1 = 1/3 \approx 0.3333333333$ ($33.3\%$) $\rightarrow$ Node 1.
> - **Rule 2:** The remaining traffic reaching Rule 2 is $2/3$. To take $1/3$ of the original traffic, Rule 2 must match with probability $P_2 = 0.50$ ($50\% \times 2/3 = 33.3\%$) $\rightarrow$ Node 2.
> - **Rule 3:** The catch-all rule captures all remaining traffic ($100\%$) $\rightarrow$ Node 3.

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
