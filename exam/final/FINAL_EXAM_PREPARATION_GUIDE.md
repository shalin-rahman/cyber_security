# Final Exam Scope & Preparation Guide

This guide establishes the comprehensive preparation roadmap, syllabus mappings, lecture slides, and corresponding hands-on laboratory exercises for the **Final Examination**.

---

## 1. Final Exam Core Syllabus Matrix

The final exam focuses on system and network security vulnerabilities, exploit mechanics, protocol design weaknesses, and kernel-level mitigations:

| Module / Topic | Lecture Slides | Practical Lab Environment | Lab Guide & Documentation | Official SEED Manual |
| :--- | :--- | :--- | :--- | :--- |
| **MAC & ARP Cache Poisoning** | [`lectures/N02_MAC_ARP.pptx`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lectures/N02_MAC_ARP.pptx) | [`lab/Web_ARP_Attack/`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/Web_ARP_Attack/) | [ARP Attack Step-by-Step Guide](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/Web_ARP_Attack/ARP_Attack_Step_By_Step_Guide.md) | [Web_ARP_Attack.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/manuals/Web_ARP_Attack.pdf) |
| **Linux Firewalls & Netfilter** | [`lectures/N07_Firewalls.pptx`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lectures/N07_Firewalls.pptx) | [`lab/Firewall/`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/Firewall/) | [Firewall Step-by-Step Guide](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/Firewall/Firewall_Step_By_Step_Guide.md) | [Web_Firewall.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/manuals/Web_Firewall.pdf) |
| **Buffer Overflow (Set-UID)** | [`lectures/S04_Buffer_Overflow.pptx`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lectures/S04_Buffer_Overflow.pptx) | [`lab/buffer-overflow-setuid-lab/`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/buffer-overflow-setuid-lab/) | [Buffer Overflow Guide](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/buffer-overflow-setuid-lab/README.md) | [SW_Buffer_Overflow_Setuid.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/manuals/SW_Buffer_Overflow_Setuid.pdf) |
| **Race Condition Vulnerabilities** | [`lectures/S07_Race_Condition.pptx`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lectures/S07_Race_Condition.pptx) | [`lab/race-condition-lab/`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/race-condition-lab/) | [Race Condition Guide](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/race-condition-lab/README.md) | [SW_Race_Condition.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/lab/manuals/SW_Race_Condition.pdf) |

---

## 2. Topic-by-Topic Theoretical & Practical Core Concepts

### A. MAC & ARP Attacks (`N02_MAC_ARP.pptx` + `Web_ARP_Attack`)
- **ARP Protocol Mechanics**: IP-to-MAC resolution on local Ethernet networks, stateless broadcast nature, lack of authentication.
- **Cache Poisoning Attacks**:
  - *ARP Request Spoofing* (`op=1`): Deceiving target ARP tables by asking for non-attacker IPs using attacker MAC.
  - *ARP Reply Spoofing* (`op=2`): Unsolicited ARP responses updating existing cache entries.
  - *Gratuitous ARP*: Broadcast ARP announcing IP changes; cache overwrite rules.
- **Man-In-The-Middle (MITM) Scenarios**:
  - Silent packet dropping (`ip_forward=0`) vs routing with TTL decrement (`ip_forward=1`).
  - Active TCP payload substitution on Telnet and Netcat with sequence number alignment.

### B. Firewalls & Packet Filtering (`N07_Firewalls.pptx` + `Firewall`)
- **Linux Netfilter Architecture**: Hooks (`NF_INET_PRE_ROUTING`, `NF_INET_LOCAL_IN`, `NF_INET_FORWARD`, `NF_INET_LOCAL_OUT`, `NF_INET_POST_ROUTING`), packet verdicts (`NF_ACCEPT`, `NF_DROP`).
- **Loadable Kernel Modules (LKM)**: Registering and unregistering netfilter hooks in the Linux kernel space.
- **Stateless vs. Stateful Filtering**:
  - Stateless match criteria: source/destination IP, port, protocol flags (`--tcp-flags SYN,ACK SYN`).
  - Stateful tracking: `conntrack` subsystem and connection states (`NEW`, `ESTABLISHED`, `RELATED`, `INVALID`).
- **Traffic Shaping & Load Balancing**:
  - Rate limiting with token bucket algorithms (`--limit`, `--limit-burst`).
  - Round-robin and probabilistic load balancing (`statistic` module with `nth` and `random` modes).

### C. Buffer Overflow (Set-UID) (`S04_Buffer_Overflow.pptx` + `buffer-overflow-setuid-lab`)
- **Stack Memory Architecture**: Function call stack, local variables, frame pointer (`$ebp`), return address (`$eip`).
- **Exploit Flow**:
  - `strcpy()` unchecked memory copy.
  - Overwriting saved return address to point into shellcode or NOP sled (`\x90`).
  - Set-UID root privilege escalation mechanics.
- **Operating System Defenses & Bypasses**:
  - Address Space Layout Randomization (ASLR).
  - Stack Guard / Canaries (`-fno-stack-protector`).
  - Non-Executable Stack (`NX`/`DEP`, `-z execstack`).

### D. Race Conditions & TOCTOU (`S07_Race_Condition.pptx` + `race-condition-lab`)
- **Time-Of-Check to Time-Of-Use (TOCTOU)**: Vulnerability window between `access()` check and `fopen()` usage.
- **Exploitation**:
  - Symlink race condition swapping `/tmp/XYZ` between a normal file and `/etc/passwd`.
  - Atomic directory exchange using `renameat2(RENAME_EXCHANGE)`.
- **Defenses**:
  - Principle of Least Privilege: Temporary privilege dropping via `seteuid(getuid())`.
  - Kernel protections: `fs.protected_symlinks=1` and `fs.protected_regular=1`.

---

## 3. Related Exam Exercise Problem Sets

The following official SEED exam exercise sheets are located in [`exam/problems/`](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/exam/problems/):
- 📄 [MAC_ARP_ex.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/exam/problems/MAC_ARP_ex.pdf)
- 📄 [Firewall_ex.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/exam/problems/Firewall_ex.pdf)
- 📄 [Buffer_Overflow_ex.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/exam/problems/Buffer_Overflow_ex.pdf)
- 📄 [Race_Condition_ex.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/exam/problems/Race_Condition_ex.pdf)
