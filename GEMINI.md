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
