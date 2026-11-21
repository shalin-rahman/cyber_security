# SEED Labs: Firewall Exploration Lab

> **Document Source:** [Web_Firewall.pdf](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Web_Firewall.pdf)  
> **Course/Lab Series:** SEED Labs (Prof. Wenliang Du)  
> **Target OS:** SEED Ubuntu 20.04 VM  
> **Output Directory:** [Firewall/](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Firewall/)

---

## Complete Lab Documentation

- 📄 **[Firewall_Step_By_Step_Guide.md](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Firewall/Firewall_Step_By_Step_Guide.md)** — **Practical Execution Guide**: Every command copyable, with step-by-step explanatory notes and expected terminal outputs right after each command.
- 📄 **[Firewall_Exploration_Lab.md](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Firewall/Firewall_Exploration_Lab.md)** — **Verbatim Lab Manual**: Unabridged conversion of all 14 pages of the official lab manual.
- 📄 **[SEED_Firewall_Lab_Guide.md](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/SEED_Firewall_Lab_Guide.md)** — Lab guide mirrored in parent directory alongside other SEED guides.

---

## Modular Lab Chapters & Tasks

| Chapter / File | Section in Manual | Core Topics & Lab Tasks |
| :--- | :--- | :--- |
| **[01_Overview_and_Container_Setup.md](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Firewall/01_Overview_and_Container_Setup.md)** | Section 1 & 2 | Overview, readings, container setup, Figure 1 network diagram, Docker/Compose commands & aliases. |
| **[02_Task1_Simple_Firewall_LKM_Netfilter.md](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Firewall/02_Task1_Simple_Firewall_LKM_Netfilter.md)** | Section 3 (Task 1) | Task 1.A (LKM hello.c & Makefile), Task 1.B (Netfilter hooks, registerFilter, printInfo, blockUDP, Tasks 1-3). |
| **[03_Task2_Stateless_Firewall_Rules.md](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Firewall/03_Task2_Stateless_Firewall_Rules.md)** | Section 4 (Task 2) | iptables background, Table 1, Task 2.A (Protecting Router), Task 2.B (Protecting Internal Network), Task 2.C (Protecting Internal Servers). |
| **[04_Task3_Connection_Tracking_Stateful_Firewall.md](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Firewall/04_Task3_Connection_Tracking_Stateful_Firewall.md)** | Section 5 (Task 3) | conntrack mechanism, Task 3.A (ICMP, UDP, TCP experiments), Task 3.B (Stateful firewall rules with `--ctstate`). |
| **[05_Task4_Limiting_Network_Traffic.md](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Firewall/05_Task4_Limiting_Network_Traffic.md)** | Section 6 (Task 4) | iptables `limit` module, average match rate, burst limit testing. |
| **[06_Task5_Load_Balancing.md](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Firewall/06_Task5_Load_Balancing.md)** | Section 7 (Task 5) | iptables `statistic` module, round-robin `nth` mode load balancing, and `random` mode load balancing. |
| **[07_Submission_and_Demonstration.md](file:///C:/Users/HabiburRahmanShalin/workstation/shaleen/iit/cyber_security/class-contents/lab-contents/Firewall/07_Submission_and_Demonstration.md)** | Section 8 | Lab report deliverables, screenshot evidence, explanation requirements. |

---

## Lab Architecture Diagram

![Figure 1: Lab setup](images/figure1_lab_setup.png)

```
       [10.9.0.0/24 External Network]                       [192.168.60.0/24 Internal Network]
   
   +--------------------+     +--------------------+          +--------------------+
   |   Attacker / Host  |     |   hostA Container  |          |  192.168.60.5      |
   |      10.9.0.1      |     |      10.9.0.5      |          +--------------------+
   +---------+----------+     +---------+----------+          |  192.168.60.6      |
             |                          |                     +--------------------+
             +------------+-------------+                     |  192.168.60.7      |
                          |                                   +---------+----------+
                          | 10.9.0.11                                   |
                   +------+------+                                      |
                   |   Router    |                                      |
                   |  Container  |                                      |
                   +------+------+                                      |
                          | 192.168.60.11                               |
                          +---------------------------------------------+
```
