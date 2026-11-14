#!/usr/bin/env bash
# ==============================================================================
# run_visual_seed_automation.sh - Visual Terminal Automation for SEED Labs
# ==============================================================================
# Designed to run directly on the SEED Ubuntu VM desktop (DISPLAY=:0) or
# invoked remotely via SSH to render live execution on the VirtualBox screen.
# ==============================================================================

set -eo pipefail

export DISPLAY="${DISPLAY:-:0}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_ROOT"

# Terminal formatting
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

# Check if we should spawn a dedicated GUI window or run in current terminal
if [[ "${1:-}" != "--in-window" && -n "$DISPLAY" && -z "${SEED_INNER_WINDOW:-}" ]]; then
  export SEED_INNER_WINDOW=1
  # Detect available terminal emulator on guest
  if command -v gnome-terminal >/dev/null 2>&1; then
    exec gnome-terminal --geometry=100x32+120+80 --title="SEED Lab Automation Runner" -- bash "$0" --in-window "$@"
  elif command -v xfce4-terminal >/dev/null 2>&1; then
    exec xfce4-terminal --geometry=100x32+120+80 --title="SEED Lab Automation Runner" --command="bash $0 --in-window $*"
  elif command -v xterm >/dev/null 2>&1; then
    exec xterm -geometry 100x32+120+80 -T "SEED Lab Automation Runner" -e "bash $0 --in-window $*"
  fi
fi

# Typewriter simulation function
type_cmd() {
  local prompt_str="seed@seed-vm:~$ "
  local cmd_str="$1"
  local speed="${2:-0.03}"

  echo -ne "${BOLD}${GREEN}${prompt_str}${NC}"
  for (( i=0; i<${#cmd_str}; i++ )); do
    echo -n "${cmd_str:$i:1}"
    sleep "$speed"
  done
  echo ""
  sleep 0.3
}

# Run visual step with typewriter effect, execution, and verification badge
exec_visual() {
  local step_title="$1"
  local command_to_run="$2"

  echo ""
  echo -e "${BOLD}${CYAN}───────────────────────────────────────────────────────────────────${NC}"
  echo -e "${BOLD}${YELLOW}▶ STEP: ${step_title}${NC}"
  echo -e "${BOLD}${CYAN}───────────────────────────────────────────────────────────────────${NC}"

  type_cmd "$command_to_run" 0.02

  set +e
  eval "$command_to_run"
  local status_code=$?
  set -e

  if [[ $status_code -eq 0 ]]; then
    echo -e "${GREEN}${BOLD}✔ [PASSED]${NC} Command executed successfully."
  else
    echo -e "${RED}${BOLD}✘ [FAILED]${NC} Returned exit code ${status_code}."
  fi
  sleep 1.2
}

clear
cat << "EOF"
  ____  _____ _____ ____    _          _        
 / ___|| ____| ____|  _ \  | |    __ _| |__  ___
 \___ \|  _| |  _| | | | | | |   / _` | '_ \/ __|
  ___) | |___| |___| |_| | | |__| (_| | |_) \__ \
 |____/|_____|_____|____/  |_____\__,_|_.__/|___/
      VISUAL LAB TASK AUTOMATION HARNESS
EOF

echo -e "${CYAN}Display target:${NC} ${BOLD}$DISPLAY${NC}"
echo -e "${CYAN}Workspace:${NC}      ${BOLD}$REPO_ROOT${NC}"
echo -e "${CYAN}Timestamp:${NC}      $(date '+%Y-%m-%d %H:%M:%S')"
sleep 1.5

# Step 1: Pre-flight environment check
exec_visual "1. Verify Docker Engine & Compose Daemon" "docker --version && docker compose version"

# Step 2: Choose mode (Single lab or all labs)
TARGET_LAB="${2:-all}"

if [[ -f "$REPO_ROOT/verify_exploits_automated.sh" ]]; then
  if [[ "$TARGET_LAB" == "all" ]]; then
    exec_visual "2. Execute Full Automated Exploitation Suite" "./verify_exploits_automated.sh --no-ui"
  else
    LAB_DIR="$REPO_ROOT/seed-web-security-docker/labs/$TARGET_LAB"
    if [[ -d "$LAB_DIR" ]]; then
      exec_visual "2. Build & Deploy Target Containers ($TARGET_LAB)" "cd $LAB_DIR && docker compose up -d"
      exec_visual "3. Verify Active Containers" "docker ps --filter 'name=$TARGET_LAB' --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'"
    else
      echo -e "${RED}Lab directory not found: $LAB_DIR${NC}"
    fi
  fi
elif [[ -d "$REPO_ROOT/class-contents/lab-contents/race-condition-lab" ]]; then
  exec_visual "2. Execute Race Condition Automated Lab" "cd $REPO_ROOT/class-contents/lab-contents/race-condition-lab && ./automate_race_condition_lab.sh"
else
  # Generic SEED environment visual check
  exec_visual "2. Check SEED Network Configuration" "ip -br a"
  exec_visual "3. Inspect Running Containers" "docker ps"
fi

# Step 3: Summary display
echo ""
echo -e "${BOLD}${GREEN}===================================================================${NC}"
echo -e "${BOLD}${GREEN}✔ SEED LAB AUTOMATION RUN COMPLETE!${NC}"
echo -e "${BOLD}${GREEN}===================================================================${NC}"
echo -e "Logs saved in: ${BOLD}$REPO_ROOT/lab_logs/${NC}"
echo ""
echo "Press [ENTER] to close this window..."
read -r
