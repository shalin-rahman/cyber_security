import paramiko
import os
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
        client.connect(host, port=port, username=user, password=password, timeout=10)
        print("[+] SSH connection established successfully.")
    except Exception as e:
        print(f"[-] Connection failed: {e}")
        return False

    # 1. Upload the visual runner script
    local_script = "run_visual_seed_automation.sh"
    remote_script = "/home/seed/run_visual_seed_automation.sh"
    print(f"[*] Uploading {local_script} to VM...")
    sftp = client.open_sftp()
    sftp.put(local_script, remote_script)
    sftp.chmod(remote_script, 0o755)
    sftp.close()
    print("[+] Script synced and made executable.")

    # 2. Prepare visual environment and spawn maximized terminal
    print("[*] Preparing desktop environment and spawning terminal...")
    launch_cmd = """
SHELL_PID=$(pgrep -u seed -n gnome-shell)
export DISPLAY=$(strings /proc/$SHELL_PID/environ | grep '^DISPLAY=' | cut -d= -f2-)
export XAUTHORITY=$(strings /proc/$SHELL_PID/environ | grep '^XAUTHORITY=' | cut -d= -f2-)
export DBUS_SESSION_BUS_ADDRESS=$(strings /proc/$SHELL_PID/environ | grep '^DBUS_SESSION_BUS_ADDRESS=' | cut -d= -f2-)

# Dismiss any open GNOME Shell activities / search overlay
gdbus call --session --dest org.gnome.Shell --object-path /org/gnome/Shell --method org.gnome.Shell.Eval "Main.overview.hide();" >/dev/null 2>&1 || true

# Close any old stuck runner instances
pkill -f run_visual_seed_automation.sh 2>/dev/null || true

# Spawn maximized terminal on the active display
gnome-terminal --maximize --title="SEED Lab Automation Runner" -- bash -c '/home/seed/run_visual_seed_automation.sh --in-window; exec bash' >/tmp/term_spawn.log 2>&1 &

sleep 1
ps -u seed -f | grep -E "run_visual|gnome-terminal" | grep -v grep
"""
    stdin, stdout, stderr = client.exec_command(launch_cmd)
    out = stdout.read().decode('utf-8')
    err = stderr.read().decode('utf-8')

    print("[*] Guest Process Status:")
    print(out)
    if err.strip():
        print("[-] Guest Warnings/Errors:\n" + err)

    client.close()
    print("[✔] Visual terminal is now open and maximized on your VirtualBox screen!")
    return True

if __name__ == "__main__":
    run()
