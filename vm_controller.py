import paramiko
import sys
import time

def run():
    host = "127.0.0.1"
    port = 2222
    user = "seed"
    password = "dees"

    print("==========================================================")
    print("  SEED Lab Visual Automation Dispatcher (Python)")
    print("==========================================================")
    print(f"[*] Connecting to SEED VM ({user}@{host}:{port})...")

    client = paramiko.SSHClient()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    
    try:
        client.connect(host, port=port, username=user, password=password, timeout=15)
        print("[+] SSH connection established.")
    except Exception as e:
        print(f"[-] Connection failed: {e}")
        return False

    print("[*] Preparing desktop session and launching visual terminal...")
    launch_cmd = """
SHELL_PID=$(pgrep -u seed -n gnome-shell)
export DISPLAY=$(strings /proc/$SHELL_PID/environ | grep '^DISPLAY=' | cut -d= -f2-)
export XAUTHORITY=$(strings /proc/$SHELL_PID/environ | grep '^XAUTHORITY=' | cut -d= -f2-)
export DBUS_SESSION_BUS_ADDRESS=$(strings /proc/$SHELL_PID/environ | grep '^DBUS_SESSION_BUS_ADDRESS=' | cut -d= -f2-)

echo "Session: DISPLAY=$DISPLAY XAUTHORITY=$XAUTHORITY"

# Dismiss any search/overview overlay
gdbus call --session --dest org.gnome.Shell --object-path /org/gnome/Shell --method org.gnome.Shell.Eval "Main.overview.hide();" >/dev/null 2>&1 || true

# Ensure executable permissions on scripts in shared folder
chmod +x /home/seed/cyber_security/*.sh 2>/dev/null || true
chmod +x /home/seed/cyber_security/class-contents/lab-contents/race-condition-lab/*.sh 2>/dev/null || true

# Launch maximized visual runner
gnome-terminal --maximize --title="SEED Lab Automation Runner" -- /bin/bash -c "cd /home/seed/cyber_security && ./run_visual_seed_automation.sh --in-window all"
echo "Terminal spawn status: $?"
"""
    stdin, stdout, stderr = client.exec_command(launch_cmd)
    out = stdout.read().decode('utf-8')
    err = stderr.read().decode('utf-8')

    print("[*] Launch output:\n" + out)
    if err.strip():
        print("[-] Warnings:\n" + err)

    client.close()
    print("[✔] Visual terminal is now open and actively typing commands on your VirtualBox screen!")
    return True

if __name__ == "__main__":
    run()
