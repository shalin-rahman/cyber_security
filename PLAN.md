# Plan: SEED Labs & Automation Harness

## Current Active Lab: Race Condition Vulnerability Lab
* **Environment:** SEED Ubuntu 20.04 VM (Oracle VirtualBox)
* **Working Directory:** `/home/seed/Downloads/Labsetup_Race/`
* **Shared Folder:** `C:\Users\HabiburRahmanShalin\workstation\shaleen\iit\cyber_security` <-> `/home/seed/cyber_security`
* **Documentation:** `class-contents/lab-contents/SEED_Race_Condition_Lab_Guide.md`

### Task Execution Roadmap & Status
1. [x] **Task 0: Environment & File Setup**
   - Synced source files (`attack_atomic.c`, `attack_basic.c`, `vulp_fixed.c`, `vulp_sleep.c`, `target_run.sh`) to `/home/seed/Downloads/Labsetup_Race/`.
   - Created safety backup `/etc/passwd.bak`.
   - Compiled binaries (`vulp`, `vulp_sleep`, `vulp_fixed`, `attack_basic`, `attack_atomic`).
   - Assigned root Set-UID permissions (`chmod 4755`) to `vulp`, `vulp_sleep`, and `vulp_fixed`.
   - Disabled kernel symlink/regular protections (`fs.protected_symlinks=0`, `fs.protected_regular=0`).

2. [ ] **Task 1: Choosing Our Target (`/etc/passwd`)**
   - Manually append root payload `test:U6aMy0wojraho:0:0:test:/root:/bin/bash` to `/etc/passwd`.
   - Test passwordless login with `su test` (Enter key).
   - Verify root privilege with `id` (`uid=0(root)`).
   - Restore `/etc/passwd` from `/etc/passwd.bak`.

3. [ ] **Task 2.A: Simulating a Slow Machine (10-second window)**
   - Terminal 1: Run `./vulp_sleep` with payload on safe symlink `/dev/null`.
   - Terminal 2: Within 10s sleep window, switch `/tmp/XYZ` symlink to `/etc/passwd`.
   - Verify `/etc/passwd` modification and restore.

4. [ ] **Task 2.B: The Real Attack (Non-Atomic Unlink/Symlink)**
   - Terminal 1: Run `./attack_basic` loop.
   - Terminal 2: Run `./target_run.sh` loop.
   - Observe sticky-bit deadlock (`-rw-r--r-- 1 root root /tmp/XYZ`).
   - Clean up with `sudo rm -f /tmp/XYZ` and restore `/etc/passwd`.

5. [ ] **Task 2.C: Improved Attack Method (Atomic Swap with `renameat2`)**
   - Terminal 1: Run `./attack_atomic` loop (uses `renameat2(RENAME_EXCHANGE)`).
   - Terminal 2: Run `./target_run.sh`.
   - Wait for `STOP... The passwd file has been changed`.
   - Verify root access via `su test`.
   - Restore `/etc/passwd`.

6. [ ] **Task 3.A: Applying Principle of Least Privilege**
   - Terminal 1: Run `./attack_atomic`.
   - Terminal 2: Run 200 iterations of `./vulp_fixed` (drops root to `seed` with `seteuid`).
   - Verify `/etc/passwd` remains untouched (`DEFENDED`).

7. [ ] **Task 3.B: Using Ubuntu 20.04 Built-in Scheme**
   - Re-enable kernel protections (`fs.protected_symlinks=1`, `fs.protected_regular=1`).
   - Terminal 1: Run `./attack_atomic`.
   - Terminal 2: Run `./target_run.sh` against original `vulp`.
   - Confirm attack is indefinitely blocked by kernel without changing code (`DEFENDED`).
   - Final cleanup.
