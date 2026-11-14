import paramiko

client = paramiko.SSHClient()
client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
client.connect('127.0.0.1', 2222, 'seed', 'dees')

test_cmd = """
SHELL_PID=$(pgrep -u seed -n gnome-shell)
echo "SHELL_PID=$SHELL_PID"
export DISPLAY=$(strings /proc/$SHELL_PID/environ | grep '^DISPLAY=' | cut -d= -f2-)
export XAUTHORITY=$(strings /proc/$SHELL_PID/environ | grep '^XAUTHORITY=' | cut -d= -f2-)
export DBUS_SESSION_BUS_ADDRESS=$(strings /proc/$SHELL_PID/environ | grep '^DBUS_SESSION_BUS_ADDRESS=' | cut -d= -f2-)
echo "DISPLAY=$DISPLAY"
echo "XAUTHORITY=$XAUTHORITY"
echo "DBUS=$DBUS_SESSION_BUS_ADDRESS"

gnome-terminal --version
"""

stdin, stdout, stderr = client.exec_command(test_cmd)
print("STDOUT:\n" + stdout.read().decode('utf-8'))
print("STDERR:\n" + stderr.read().decode('utf-8'))
client.close()
