import paramiko
import os
import time

def launch_visual_terminal():
    host = "127.0.0.1"
    port = 2222
    user = "seed"
    password = "dees"

    client = paramiko.SSHClient()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    print("[*] Connecting via SSH...")
    client.connect(host, port=port, username=user, password=password, timeout=10)
    print("[+] Connected!")

    # 1. Upload latest run_visual_seed_automation.sh
    print("[*] Uploading run_visual_seed_automation.sh...")
    sftp = client.open_sftp()
    sftp.put("run_visual_seed_automation.sh", "/home/seed/run_visual_seed_automation.sh")
    sftp.chmod("/home/seed/run_visual_seed_automation.sh", 0o755)
    sftp.close()
    print("[+] Upload complete.")

    # 2. Extract active environment from the running gnome-shell dynamically
    launch_script = """
SHELL_PID=$(pgrep -u seed -n gnome-shell)
export DISPLAY=$(strings /proc/$SHELL_PID/environ | grep '^DISPLAY=' | cut -d= -f2-)
export XAUTHORITY=$(strings /proc/$SHELL_PID/environ | grep '^XAUTHORITY=' | cut -d= -f2-)
export DBUS_SESSION_BUS_ADDRESS=$(strings /proc/$SHELL_PID/environ | grep '^DBUS_SESSION_BUS_ADDRESS=' | cut -d= -f2-)

echo "Environment: DISPLAY=$DISPLAY XAUTHORITY=$XAUTHORITY DBUS=$DBUS_SESSION_BUS_ADDRESS"

# Dismiss any search/Activities overlay if open on screen
xdotool key Escape 2>/dev/null || true
sleep 0.5

# Spawn terminal
gnome-terminal --geometry=100x32+120+80 --title="SEED Lab Automation Runner" -- bash -c '/home/seed/run_visual_seed_automation.sh --in-window; exec bash' >/tmp/term_spawn.log 2>&1 &

sleep 1
cat /tmp/term_spawn.log
ps -u seed -f | grep -E "run_visual|gnome-terminal" | grep -v grep
"""

    print("[*] Triggering visual terminal on guest screen...")
    stdin, stdout, stderr = client.exec_command(launch_script)
    out = stdout.read().decode('utf-8')
    err = stderr.read().decode('utf-8')
    print("Execution Output:\n" + out)
    if err:
        print("Execution Error:\n" + err)

    client.close()
    print("[✔] Visual terminal dispatched successfully to VirtualBox desktop!")

if __name__ == "__main__":
    launch_visual_terminal()
