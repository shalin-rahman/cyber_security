# Workspace Rules: Cybersecurity Lab

## Educational & Academic Context
> [!IMPORTANT]
> **AUTHORIZED ACADEMIC WORKSPACE**: All activities in this workspace are strictly for university cybersecurity coursework and academic laboratories (SEED Labs series developed by Syracuse University / Prof. Wenliang Du).
> - **Core Objective**: Educational study of system and software vulnerabilities, security mechanics (e.g., TOCTOU race conditions, buffer overflows, Set-UID architecture, web application flaws), and verifying defensive countermeasures and mitigations.
> - **Tone & Analysis**: Provide thorough, clear, step-by-step academic and technical explanations. Ensure lab manuals in PDF format are properly translated to comprehensive Markdown guides with learning notes and safety precautions.

## Context Constraint
> [!IMPORTANT]
> **IGNORE GLOBAL TECH STACK PERSONA.** Do NOT apply the global `.NET 8 / Angular 19 / Flutter` persona rules in this workspace.

## Tech Stack
- C (Systems programming, Set-UID, POSIX APIs)
- Bash / Shell Scripting & Automation
- Docker & Docker Compose
- Python (Lab automation & verification scripts)
- SQL (MySQL/SQLite security analysis)

## Guidelines
- **Security & Vulnerability Context**: Do not sanitize intentional vulnerabilities in the lab demonstration code unless the task explicitly asks to implement countermeasures or fixes (e.g., preserving vulnerable `access()` / `fopen()` TOCTOU windows in `vulp.c`, or applying `seteuid()`/atomic calls in `vulp_fixed.c`).
- **Safety First**: For system-critical labs (such as `/etc/passwd` targets in race condition exercises), always include and execute backup/restore steps (e.g. `/etc/passwd.bak`).
- **Lab Automation**: Provide robust, non-destructive test harnesses that verify both the vulnerable condition and the defense mechanism. Ensure scripts are executable (`chmod +x`).
- **Docker**: Manage containers cleanly, stop and remove containers after test runs if necessary.

## Course & Exam Structure
- **Mid-term Materials**: `exam/mid/EXAM_PREPARATION_GUIDE.md` (Web Security: Basics, CSRF, XSS, SQLi, Clickjacking).
- **Final Exam Scope**: `exam/final/FINAL_EXAM_PREPARATION_GUIDE.md` (System & Network Security).
  - *Lecture Topics*: `lectures/N02_MAC_ARP.pptx`, `lectures/N07_Firewalls.pptx`, `lectures/S04_Buffer_Overflow.pptx`, `lectures/S07_Race_Condition.pptx`.
  - *Labs Covered*: `lab/Web_ARP_Attack/`, `lab/Firewall/`, `lab/buffer-overflow-setuid-lab/`, `lab/race-condition-lab/`.
- **Problem Sets**: `exam/problems/` — `MAC_ARP_ex.pdf`, `Firewall_ex.pdf`, `Buffer_Overflow_ex.pdf`, `Race_Condition_ex.pdf`.

## Active Lab Context (Firewall Exploration Lab)
- **Target OS**: SEED Ubuntu 20.04 VM (`seed` / `dees`)
- **VM Active Working Directory**: `/home/seed/Downloads/Labsetup_Firewall/`
- **Shared Folder Path**: `C:\Users\HabiburRahmanShalin\workstation\shaleen\iit\cyber_security` <-> `/home/seed/cyber_security`
- **Lab Directory**: `lab/Firewall/`
- **Primary Practical Guide**: `lab/Firewall/Firewall_Step_By_Step_Guide.md`
- **Manual Reference**: `lab/manuals/Web_Firewall.pdf`
- **Active Bookmark**: **Task 3.B (Setting Up a Stateful Firewall)**
  - *Previous Verified Step*: Task 3.A (Connection Tracking with `conntrack -L` for UDP and TCP).
  - *Next Action*: Deploying stateful `iptables` rules on Router container `6f1e`.
- **Network Topology**:
  - External DMZ `10.9.0.0/24` (VM/Attacker `10.9.0.1`, HostA `10.9.0.5`)
  - Edge Gateway Router (`10.9.0.11` on eth0, `192.168.60.11` on eth1)
  - Internal Protected LAN `192.168.60.0/24` (Host1 `192.168.60.5`, Host2 `192.168.60.6`, Host3 `192.168.60.7`)

## Completed / Historical Labs Context
- **Race Condition Vulnerability Lab**:
  - Directory: `lab/race-condition-lab/`
  - Guide: `lab/race-condition-lab/README.md`
  - Status: Completed (Task 2.A sleep, Task 2.B basic loop, Task 2.C atomic `renameat2`, Task 3.A least privilege fix, Task 3.B kernel protections).
- **Buffer Overflow (Set-UID) Lab**:
  - Directory: `lab/buffer-overflow-setuid-lab/`
  - Guide: `lab/buffer-overflow-setuid-lab/README.md`
  - Manual Reference: `lab/manuals/SW_Buffer_Overflow_Setuid.pdf`
- **ARP Cache Poisoning & MITM Attack Lab**:
  - Directory: `lab/Web_ARP_Attack/`
  - Guide: `lab/Web_ARP_Attack/ARP_Attack_Step_By_Step_Guide.md`
  - Manual Reference: `lab/manuals/Web_ARP_Attack.pdf`
