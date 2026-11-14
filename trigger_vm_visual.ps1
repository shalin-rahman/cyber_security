<#
.SYNOPSIS
    Triggers the Visual SEED Lab Automation Runner on the VirtualBox VM desktop.
#>

param(
    [string]$VMHost = "127.0.0.1",
    [int]$Port = 2222,
    [string]$User = "seed",
    [string]$Lab = "all"
)

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  SEED Lab Visual Automation Trigger (VirtualBox Host)"   -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "Target VM : $User@$VMHost`:$Port" -ForegroundColor Yellow
Write-Host "Lab Target: $Lab" -ForegroundColor Yellow
Write-Host ""

# Step 1: Copy runner script to the VM home directory
Write-Host "[1/2] Syncing automation runner script to VM..." -ForegroundColor Cyan
scp -P $Port -o StrictHostKeyChecking=no .\run_visual_seed_automation.sh "${User}@${VMHost}:~/run_visual_seed_automation.sh"

if ($LASTEXITCODE -ne 0) {
    Write-Host "✘ Failed to copy runner script via SCP." -ForegroundColor Red
    exit $LASTEXITCODE
}

# Step 2: Dynamically detect GNOME display session from gnome-shell process and launch
Write-Host "[2/2] Launching visual terminal on guest desktop..." -ForegroundColor Cyan

$RemoteCmd = @'
SHELL_PID=$(pgrep -u seed -n gnome-shell)
export DISPLAY=$(strings /proc/$SHELL_PID/environ | grep '^DISPLAY=' | cut -d= -f2-)
export XAUTHORITY=$(strings /proc/$SHELL_PID/environ | grep '^XAUTHORITY=' | cut -d= -f2-)
export DBUS_SESSION_BUS_ADDRESS=$(strings /proc/$SHELL_PID/environ | grep '^DBUS_SESSION_BUS_ADDRESS=' | cut -d= -f2-)

chmod +x ~/run_visual_seed_automation.sh

# Dismiss any search overlay
xdotool key Escape 2>/dev/null || true
sleep 0.3

# Spawn terminal
gnome-terminal --geometry=100x32+120+80 --title="SEED Lab Automation Runner" -- bash -c '~/run_visual_seed_automation.sh --in-window; exec bash' >/tmp/term_spawn.log 2>&1 &

sleep 1
cat /tmp/term_spawn.log 2>/dev/null || true
echo "[+] Terminal launched on display $DISPLAY."
'@

ssh -p $Port -o StrictHostKeyChecking=no "${User}@${VMHost}" $RemoteCmd

Write-Host ""
Write-Host "✔ Check your VirtualBox window now — the terminal is running live on your desktop." -ForegroundColor Green
