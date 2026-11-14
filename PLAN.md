# Plan: SEED Lab Visual Automation Runner

## Goal
Build and configure a visual terminal automation harness for SEED Lab tasks running in Oracle VirtualBox. The runner displays live command typing, real-time container lifecycle execution, exploit verification, and pass/fail indicators directly on the VM desktop display (`DISPLAY=:0`).

## Architecture
- **Host Component (Windows PowerShell):** `trigger_vm_visual.ps1`
  - Connects to the SEED VM via SSH / Host-Only / NAT.
  - Passes the visual execution command targeting the active X-display.
- **Guest Component (Bash):** `run_visual_seed_automation.sh`
  - Spawns a floating terminal window on the guest desktop (`DISPLAY=:0`).
  - Simulates human typing for each task step (Docker setup, exploit triggering, HTTP check, DB verification).
  - Integrates with the existing `verify_exploits_automated.sh` test suite.
  - Displays formatted colored output and a final verification table.

## Atomic Steps
1. [x] Inspect existing repo structure (`verify_exploits_automated.sh`, labs directory).
2. [x] Create `run_visual_seed_automation.sh` inside the workspace (ready to run directly inside the VM or via shared folder / SSH).
3. [x] Create `trigger_vm_visual.ps1` on Windows host to trigger execution over SSH with configurable IP/Port.
4. [x] Verify script syntax and execution permissions (`chmod +x`).
5. [x] Provide clear usage instructions.
