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

## Active Lab Context (Race Condition Lab)
- **Target OS**: SEED Ubuntu 20.04 VM (`seed` / `dees`)
- **VM Active Working Directory**: `/home/seed/Downloads/Labsetup_Race/`
- **Shared Folder Path**: `C:\Users\HabiburRahmanShalin\workstation\shaleen\iit\cyber_security` <-> `/home/seed/cyber_security`
- **Lab Source Directory**: `/home/seed/cyber_security/class-contents/lab-contents/race-condition-lab/`
- **Primary Guide Document**: `class-contents/lab-contents/SEED_Race_Condition_Lab_Guide.md`
- **Core Files & Binaries**:
  - `vulp.c` / `vulp` (Set-UID root: `chmod 4755 vulp`)
  - `vulp_sleep.c` / `vulp_sleep` (Task 2.A: 10s sleep Set-UID root)
  - `attack_basic.c` / `attack_basic` (Task 2.B: non-atomic unlink/symlink loop)
  - `target_run.sh` (Task 2.B / 2.C: automated victim loop feeding payload)
  - `attack_atomic.c` / `attack_atomic` (Task 2.C: atomic swap with `renameat2(RENAME_EXCHANGE)`)
  - `vulp_fixed.c` / `vulp_fixed` (Task 3.A: least-privilege defense via `seteuid(getuid())`)
- **Kernel Protections**:
  - `sudo sysctl -w fs.protected_symlinks=0` (Disabled for Tasks 2.A, 2.B, 2.C, 3.A)
  - `sudo sysctl -w fs.protected_regular=0` (Disabled for Tasks 2.A, 2.B, 2.C, 3.A)
  - `sudo sysctl -w fs.protected_symlinks=1` (Enabled for Task 3.B evaluation)
  - `sudo sysctl -w fs.protected_regular=1` (Enabled for Task 3.B evaluation)
- **Current Execution Status**:
  - VM running and files synced to `/home/seed/Downloads/Labsetup_Race/`.
  - Backup `/etc/passwd.bak` created.
  - Comprehensive step-by-step documentation with short notes and expected outputs updated in `SEED_Race_Condition_Lab_Guide.md`.
