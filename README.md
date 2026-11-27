# Cyber Security — SEED Web Security Docker Learning Environment

A hands-on, Docker-first Linux, DevOps, Web Application, and Cybersecurity Learning Environment based on the SEED Labs 2.0 Web Security series.

For authorized educational use only. All vulnerable services run inside isolated Docker containers on your local host system.

Official SEED Labs Project: https://seedsecuritylabs.org/labs.html

---

## 1. Positioning & Educational Intent

This repository provides Docker-first learning environments and comprehensive documentation for selected SEED Web Security labs. Each lab is validated individually against official SEED documentation to run in lightweight, locally built Docker containers without requiring VirtualBox, VMware, or heavy pre-built virtual machines.

The environment follows a structured 3-Layer Learning Framework:

```
+-----------------------------------------------------------------------+
| LAYER 1: DOCKER ENGINE (HOST MACHINE)                                 |
| Image building, container lifecycle, port forwarding, networks,      |
| container resource limits, log streaming                              |
+-----------------------------------------------------------------------+
                                   |
                                   v
+-----------------------------------------------------------------------+
| LAYER 2: LINUX CONTAINER USER SPACE                                   |
| Interactive container shell (docker exec -it <container> bash),       |
| identity (whoami/id), process hierarchy (ps aux), permissions, env    |
+-----------------------------------------------------------------------+
                                   |
                                   v
+-----------------------------------------------------------------------+
| LAYER 3: SECURITY & APPLICATION LOGIC                                 |
| HTTP protocols, sessions, web application mechanics, database         |
| vulnerabilities (SQLi, XSS, CSRF, Clickjacking, Shellshock), defenses  |
+-----------------------------------------------------------------------+
```

---

### Host Browser vs. Docker Internal Network Routing Path

```
HOST BROWSER (Windows / Linux / macOS)
    |
    | Connects to: http://localhost:<port>  OR  http://<domain>:<port> (via 127.0.0.1)
    v
HOST NETWORK STACK (127.0.0.1 / localhost)
    |
    | Port Forwarding Rule: Host Port (e.g. 10080) -> Container Port (e.g. 80)
    v
DOCKER ENGINE / WSL2 VM BRIDGE
    |
    | Virtual Bridge Interface: net-10.9.0.0-* (Subnet 10.9.0.0/24)
    v
CONTAINER USER SPACE
    |-- Internal Container IPs (e.g. 10.9.0.5, 10.9.0.6 — container-to-container routing)
```

> **IMPORTANT HOST ROUTING NOTICE**:  
> Do **not** map internal container IPs (`10.9.0.5`) directly in your host `/etc/hosts` file when using Docker Desktop on Windows or macOS. Docker Desktop runs inside a lightweight WSL2 / Hyper-V VM where internal container IPs are not directly routable from the host OS adapter. Map `127.0.0.1 <domain>` in host hosts files, then visit `http://<domain>:<published_port>`.

---

## 2. Global Laboratory Index & Compatibility Matrix

| Lab Module | Security Topic | Implementation Type | Official SEED Reference | Host Domain Mapping | Precise Validation Status |
|------------|----------------|---------------------|-------------------------|---------------------|---------------------------|
| [`labs/01-sql-injection`](lab/seed-web-security-docker/labs/01-sql-injection/README.md) | SQL Injection | Official SEED source adapted for Docker | [SEED SQLi Manual](https://seedsecuritylabs.org/Labs_20.04/Web/Web_SQL_Injection/) | `www.seed-server.com:10080` | `TASK-TESTED`<br>`BUILD-VALIDATED` |
| [`labs/02-xss`](lab/seed-web-security-docker/labs/02-xss/README.md) | Cross-Site Scripting | Official SEED source adapted for Docker | [SEED XSS Manual](https://seedsecuritylabs.org/Labs_20.04/Web/Web_XSS_Elgg/) | `www.seed-server.com:10081` | `TASK-TESTED`<br>`BUILD-VALIDATED` |
| [`labs/03-csrf`](lab/seed-web-security-docker/labs/03-csrf/README.md) | Cross-Site Request Forgery | Official SEED source adapted for Docker | [SEED CSRF Manual](https://seedsecuritylabs.org/Labs_20.04/Web/Web_CSRF_Elgg/) | `www.seed-server.com:10082`<br>`www.attacker32.com:10083` | `TASK-TESTED`<br>`BUILD-VALIDATED` |
| [`labs/04-clickjacking`](lab/seed-web-security-docker/labs/04-clickjacking/README.md) | Clickjacking UI Redress | Official SEED source adapted for Docker | [SEED Clickjacking Manual](https://seedsecuritylabs.org/Labs_20.04/Web/Web_Clickjacking/) | `www.cjlab.com:10084`<br>`www.cjlab-attacker.com:10085` | `TASK-TESTED`<br>`BUILD-VALIDATED` |
| [`labs/05-shellshock`](lab/seed-web-security-docker/labs/05-shellshock/README.md) | Shellshock CGI (CVE-2014-6271) | Official SEED source adapted for Docker | [SEED Shellshock Manual](https://seedsecuritylabs.org/Labs_20.04/Web/Shellshock/) | `localhost:10086/cgi-bin/vul.cgi` | `TASK-TESTED`<br>`BUILD-VALIDATED` |

---

## 3. Host System Hardware Profiles & Requirements

Run one vulnerable laboratory environment at a time unless testing multi-lab scenarios.

| Resource Profile | CPU Cores | Total System RAM | Free Disk Space | Operational Scope |
|------------------|-----------|------------------|-----------------|-------------------|
| **Minimum** | 4 Logical Cores | 8 GB RAM | 20 GB Disk Space | Running 1 lab container set at a time |
| **Recommended** | 6–8 Cores | 16 GB RAM | 40 GB Disk Space | Active lab + VS Code + browser DevTools |
| **Advanced** | 8+ Cores | 32 GB RAM | 60+ GB SSD | Multiple lab instances + custom security tooling |

---

## 4. System Environment Health Verification (`doctor`)

Before launching containers, run the interactive environment diagnostic doctor script to verify Docker daemon liveness, port availability, disk space, and memory allocation.

**Windows PowerShell:**
```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
.\lab\seed-web-security-docker\scripts\doctor.ps1
```

**Linux / WSL2 Bash:**
```bash
chmod +x lab/seed-web-security-docker/scripts/doctor.sh
./lab/seed-web-security-docker/scripts/doctor.sh
```

---

## 5. Hostname Configuration (Local DNS Overrides)

Several labs use domain names (`www.seed-server.com`, `www.attacker32.com`, `www.cjlab.com`, `www.cjlab-attacker.com`) to demonstrate cross-origin security properties (such as Same-Origin Policy and Cross-Site Request Forgery).

### Windows Setup (PowerShell as Administrator)
Right-click PowerShell -> "Run as administrator":

```powershell
$hostsFile = "C:\\Windows\\System32\\drivers\\etc\\hosts"
$entries = @(
    "127.0.0.1     www.seed-server.com",
    "127.0.0.1   www.attacker32.com",
    "127.0.0.1    www.cjlab.com",
    "127.0.0.1    www.cjlab-attacker.com"
)
foreach ($entry in $entries) {
    $hostName = ($entry -split '\s+')[1]
    if (-not (Select-String -Path $hostsFile -Pattern $hostName -Quiet)) {
        Add-Content -Path $hostsFile -Value $entry
        Write-Host "[ADDED] $entry" -ForegroundColor Green
    } else {
        Write-Host "[PRESENT] $hostName" -ForegroundColor Yellow
    }
}
```

### Linux / WSL2 Setup
```bash
sudo tee -a /etc/hosts << 'EOF'
    127.0.0.1     www.seed-server.com
    127.0.0.1   www.attacker32.com
    127.0.0.1    www.cjlab.com
    127.0.0.1    www.cjlab-attacker.com
EOF
```

---

## 6. The 3-Layer Operational Learning Sequence

Every laboratory follows a consistent 3-Layer workflow outlined in [`docs/common-workflow.md`](lab/seed-web-security-docker/docs/common-workflow.md):

### Layer 1 — Docker Commands (Executed on Host Terminal)

Navigate to the target lab directory and run Docker lifecycle commands:

```powershell
# Example: Navigating to Lab 01 (SQL Injection)
cd lab\seed-web-security-docker\labs\01-sql-injection

# 1. Build container images from local Dockerfiles and launch containers
docker compose up -d --build

# 2. Inspect container status and verified exposed host ports
docker compose ps

# 3. Inspect isolated container bridge network
docker network inspect net-10.9.0.0-sqli

# 4. View real-time container log output
docker compose logs -f
```

### Layer 2 — Linux Container Commands (Inside Container Shell)

**Transition to Layer 2:** Enter the running Linux web server container interactively.

```powershell
# Open interactive bash shell inside container
docker exec -it www-10.9.0.5 bash
```

*Terminal prompt changes to:* `root@www-10.9.0.5:/#`

Run internal Linux system and service diagnostics:
```bash
# 1. Verify user identity and process privileges
whoami
# Output: root

id
# Output: uid=0(root) gid=0(root) groups=0(root)

# 2. Verify container hostname and IP address
hostname
ip addr show eth0

# 3. Inspect application directory structure
cd /var/www/html
ls -la

# 4. Read vulnerable source code
cat index.php

# 5. Inspect running process tree (Apache master vs worker processes)
ps aux

# 6. Verify environment variables (e.g., database connection host)
env | grep MYSQL

# 7. Check active network listeners
ss -tlnp

# 8. View Apache web server access and error logs
tail -f /var/log/apache2/access.log
tail -f /var/log/apache2/error.log

# 9. Test connection to internal database container
mysql -h 10.9.0.6 -u root -pdees sqllab_users -e "SHOW TABLES;"

# 10. Exit container shell back to host terminal
exit
```

*Terminal prompt reverts to host PowerShell prompt:* `PS C:\...>`

### Layer 3 — Security & Application Execution

1. Perform vulnerability tasks in your host web browser:
   - Lab 01 (SQLi): `http://localhost:10080` or `http://www.seed-server.com`
   - Lab 02 (XSS): `http://localhost:10081` or `http://www.seed-server.com`
   - Lab 03 (CSRF): `http://localhost:10082` (Target) and `http://localhost:10083` (Attacker)
   - Lab 04 (Clickjacking): `http://localhost:10084` (Target) and `http://localhost:10085` (Attacker)
   - Lab 05 (Shellshock): `http://localhost:10086/cgi-bin/vul.cgi`

2. For API / Header attacks (Shellshock / SQLi via command line), use `curl.exe` in PowerShell:
   ```powershell
   # Shellshock remote code execution test
   curl.exe -A "() { :; }; echo; echo Content-Type: text/plain; echo; id" `
     http://localhost:10086/cgi-bin/vul.cgi
   ```

3. Query database state directly from host terminal:
   ```powershell
   docker exec -it mysql-10.9.0.6 mysql -u root -pdees -e "SELECT Name, Salary FROM sqllab_users.credential;"
   ```

4. Implement security countermeasures in source files and verify defense effectiveness.

5. Stop or reset the laboratory:
   ```powershell
   # Stop containers (preserves database state)
   docker compose down

   # Full reset (destroys database volumes and rebuilds clean state)
   docker compose down -v
   docker compose up -d --build
   ```

---

## 7. Workspace Repository Architecture

```
cyber_security/
├── README.md                        Root entry point (this file)
├── GEMINI.md                        AI agent context & workspace rules
├── LICENSE, SECURITY.md, CODE_OF_CONDUCT.md, CONTRIBUTING.md
│
├── exam/
│   ├── mid/
│   │   └── EXAM_PREPARATION_GUIDE.md   Web Security (W01–W05): CSRF, XSS, SQLi, Clickjacking
│   ├── final/
│   │   └── FINAL_EXAM_PREPARATION_GUIDE.md   System & Network Security
│   └── problems/
│       ├── MAC_ARP_ex.pdf
│       ├── Firewall_ex.pdf
│       ├── Buffer_Overflow_ex.pdf
│       └── Race_Condition_ex.pdf
│
├── lectures/
│   ├── N02_MAC_ARP.pptx
│   ├── N07_Firewalls.pptx
│   ├── S04_Buffer_Overflow.pptx
│   ├── S07_Race_Condition.pptx
│   └── W01–W05_*.pptx              Web Security lecture slides
│
├── lab/
│   ├── manuals/                     Official SEED PDF lab manuals
│   ├── Firewall/                    Active lab (Task 3.B: Stateful Firewall)
│   │   ├── Firewall_Step_By_Step_Guide.md
│   │   └── log.txt / images/
│   ├── Web_ARP_Attack/
│   │   └── ARP_Attack_Step_By_Step_Guide.md
│   ├── buffer-overflow-setuid-lab/
│   │   └── README.md               Master guide + source files
│   ├── race-condition-lab/
│   │   └── README.md               Master guide + source files
│   ├── seed-web-security-docker/   Full Docker web lab suite (5 labs)
│   └── lab_logs/                   Execution run logs
│
├── docs/
│   ├── GEMINI.md, PLAN.md, CHANGELOG.md
│   └── CONTRIBUTING.md, CODE_OF_CONDUCT.md, SECURITY.md
│
└── script-and tools/
    ├── start_interactive_learning_env.sh
    ├── stop_interactive_learning_env.sh
    ├── run_visual_seed_automation.sh
    ├── verify_exploits_automated.sh
    ├── open_labs_in_browser.sh
    ├── trigger_vm_visual.ps1
    └── vm_controller.py
```

---

## 8. Global Maintenance & Diagnostics Commands

```powershell
# Run environment doctor diagnostic tool
.\lab\seed-web-security-docker\scripts\doctor.ps1

# Show active running lab containers
.\lab\seed-web-security-docker\scripts\status.ps1

# Stop all lab containers and clean lab bridge networks
.\lab\seed-web-security-docker\scripts\cleanup.ps1

# Complete teardown including container images and build cache
.\lab\seed-web-security-docker\scripts\cleanup.ps1 -All
```

---

## 9. Official Educational References

- Official SEED Lecture Sync: [SEED Lecture & Reference Sitemap](lab/seed-web-security-docker/docs/lectures-and-references.md)
- SEED Security Labs Project: https://seedsecuritylabs.org/
- SEED Web Security Series: https://seedsecuritylabs.org/labs.html
- Authoritative Textbook: *Computer & Internet Security: A Hands-on Approach* (2nd Edition) by Prof. Wenliang Du
- Video Lectures: https://www.handsonsecurity.net/video.html
- Docker Documentation: https://docs.docker.com/
