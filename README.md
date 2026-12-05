# MonitorsTwo CSEC Lab

[![License: Educational](https://img.shields.io/badge/License-Educational%20Use-blue.svg)](LICENSE)
[![Docker](https://img.shields.io/badge/Docker-Required-2496ED?logo=docker&logoColor=white)](https://www.docker.com/)
[![Linux](https://img.shields.io/badge/OS-Linux-FCC624?logo=linux&logoColor=black)](https://www.linux.org/)

**Created by:** [Natnael Tariku](https://www.linkedin.com/in/natnael-tariku/) | CSEC Cybersecurity Club

A complete penetration testing lab replicating HackTheBox MonitorsTwo. Practice web exploitation, container escapes, and privilege escalation in a safe, isolated environment.

---

## 🎯 What You'll Learn

- **Web Exploitation** - CVE-2022-46169 (Cacti 1.2.22 RCE)
- **Container Privilege Escalation** - SUID abuse and capability exploitation
- **Database Enumeration** - Credential extraction and password cracking
- **Docker Container Escape** - CVE-2021-41091 exploitation
- **Full System Compromise** - From web shell to host root

**🏁 Two CSEC flags to capture!**

---

## 🚀 Quick Start

### Prerequisites
- **OS:** Linux (Ubuntu/Debian recommended)
- **Docker:** Docker and Docker Compose installed
- **Resources:** 2GB RAM, 5GB disk space
- **Access:** Root/sudo privileges

### Install Docker (if needed)
```bash
sudo apt update
sudo apt install -y docker.io docker-compose
sudo systemctl start docker
sudo systemctl enable docker
```

### Deploy Lab

**Windows:**
```cmd
cd C:\path\to\monitorstwo-csec-lab
.\scripts\windows\deploy-lab-simulated.bat
```

**Linux:**
```bash
cd /path/to/monitorstwo-csec-lab
sudo ./scripts/linux/deploy-lab-simulated.sh
```

✅ **Simulated Mode** (Recommended)
- Works with **any Docker version** (20.x, 28.x, etc.)
- No system-wide changes
- Safe for any environment
- Functionally identical to vulnerable mode

⚠️ **Note:** Vulnerable Docker mode (deploy-lab-vulnerable) is **Linux-only** and requires system-wide Docker downgrade. Not available for Windows.

### Wait for Initialization
The script will:
- Build/load Docker containers (Cacti + MySQL)
- Create `marcus` user on host system
- Generate random CSEC flags
- Configure network and permissions

**Wait 60-90 seconds** for containers to fully start.

### Access the Lab
- **URL:** http://localhost:8080/cacti/
- **Admin Login:** admin / admin123
- **Network:** Containers run on `172.22.0.0/24`

### Verify Lab is Running
```bash
# Check containers
docker ps

# Should see:
# - lab-cacti-portable
# - lab-db-portable

# Test web access
curl -I http://localhost:8080/cacti/
# Should return: HTTP/1.1 200 OK
```

---

## 🎯 Lab Objectives

**Attack Chain:**
```
Recon → CVE-2022-46169 RCE → Container Root → Database Dump → 
Crack Hash → SSH → Docker Escape → Host Root
```

**Skills Practiced:**
- Web application exploitation (Cacti RCE)
- Container privilege escalation (SUID capsh)
- Database enumeration and credential extraction
- Password cracking (bcrypt hashes)
- Lateral movement via SSH
- Docker container escape (CVE-2021-41091)

**🏁 Capture 2 CSEC Flags:**
- User flag in container: `/var/www/html/flag_user.txt`
- Root flag on host: `/root/flag_root.txt`

**📖 Complete exploitation walkthrough:** [CHEAT-SHEET.md](CHEAT-SHEET.md)

---

## 🔧 Lab Management

### Start Lab (After Deployment)

**Windows:**
```cmd
.\scripts\windows\start-lab.bat
```

**Linux:**
```bash
sudo ./scripts/linux/start-lab.sh
```

Starts the containers if they were stopped.

### Stop Lab

**Windows:**
```cmd
.\scripts\windows\stop-lab.bat
```

**Linux:**
```bash
sudo ./scripts/linux/stop-lab.sh
```

Stops containers without removing them (data preserved).

### Reset Lab (Between Users/Attempts)

**Windows:**
```cmd
.\scripts\windows\reset-lab.bat
```

**Linux:**
```bash
sudo ./scripts/linux/reset-lab.sh
```

Regenerates flags and resets container state without rebuilding.

### View Logs (Troubleshooting)
```bash
# Cacti logs
sudo docker-compose -f lab/docker-compose.yml logs -f cacti

# Database logs
sudo docker-compose -f lab/docker-compose.yml logs -f db
```

### Common Issues

**Windows-Specific:**

**Docker Desktop not starting:**
- Enable WSL2 in Windows Features
- Update Docker Desktop to latest version
- Ensure virtualization is enabled in BIOS

**Scripts won't run:**
- Run Command Prompt or PowerShell as Administrator
- Navigate to the scripts folder: `cd C:\path\to\monitorstwo-csec-lab\scripts\windows`
- Double-click the .bat file or run from command line

**Can't connect to web interface:**
```cmd
REM Check containers are running
docker ps

REM Restart containers
cd lab
docker-compose restart
```

**Linux-Specific:**

**Can't connect to web interface:**
```bash
# Check containers are running
docker ps

# Restart containers
cd lab && sudo docker-compose restart
```

**Exploit not working (no reverse shell):**
- ⚠️ Use Docker bridge IP `172.22.0.1`, **NOT** `127.0.0.1`
- Find correct IP: `docker network inspect htb-monitorstwo-lab_cacti_net | grep Gateway`

**Marcus user doesn't exist:**
- Deployment scripts auto-create marcus
- If needed: `sudo useradd -m -s /bin/bash marcus && echo 'marcus:funkymonkey' | sudo chpasswd`

---

## 🔐 Technical Details

### Cross-Platform Support

| Platform | Deployment | Scripts Format | Requirements |
|----------|------------|----------------|--------------|
| **Windows** | Simulated only | .bat files | Docker Desktop, WSL2 |
| **Linux** | Simulated + Vulnerable | .sh files | Docker, Docker Compose |

**Why Simulated Mode for Windows?**
- Docker on Windows runs in WSL2 (Linux VM)
- Native Docker downgrade not applicable
- Simulated mode teaches identical techniques
- Safer for educational environments

### Deployment Modes

| Mode | Docker Version | Platforms | Safety | Realism |
|------|----------------|-----------|--------|---------|
| **Simulated** | Any (20.x, 28.x) | Windows + Linux | ✅ No system changes | Functionally identical |
| **Vulnerable** | Downgrade to 20.10.8 | Linux only | ⚠️ System-wide | Authentic CVE |

Both modes teach the same exploitation techniques.

### Credentials Reference

| Service | Username | Password |
|---------|----------|----------|
| Cacti Web | admin | admin123 |
| MySQL | root | root_cacti |
| SSH (marcus) | marcus | funkymonkey |

---

## 📂 Repository Structure

```
├── README.md                     # This file - setup and overview
├── CHEAT-SHEET.md                # Complete exploitation walkthrough
├── LICENSE                       # Educational use license
├── .gitignore                    # Git exclusions
├── scripts/                      # Deployment and management scripts
│   ├── windows/                  # Windows batch scripts (.bat)
│   │   ├── deploy-lab-simulated.bat
│   │   ├── start-lab.bat
│   │   ├── stop-lab.bat
│   │   └── reset-lab.bat
│   └── linux/                    # Linux shell scripts (.sh)
│       ├── deploy-lab-simulated.sh
│       ├── deploy-lab-vulnerable.sh (Linux only)
│       ├── start-lab.sh
│       ├── stop-lab.sh
│       └── reset-lab.sh
└── lab/
    ├── docker-compose.yml        # Container orchestration
    ├── cacti/                    # Cacti Dockerfile and configs
    └── backups/                  # Database SQL and Docker images
```

---

## 📚 Documentation

- **[CHEAT-SHEET.md](CHEAT-SHEET.md)** - Step-by-step exploitation guide with all commands
- **[LICENSE](LICENSE)** - Educational use terms

---

## 🎓 CVE Information

- **CVE-2022-46169** - Cacti ≤ 1.2.22 Unauthenticated RCE  
  https://nvd.nist.gov/vuln/detail/CVE-2022-46169

- **CVE-2021-41091** - Docker < 20.10.9 Privilege Escalation  
  https://nvd.nist.gov/vuln/detail/CVE-2021-41091

---

## ⚖️ Legal Disclaimer

**Educational purposes only.** Only use on systems you own or have explicit permission to test. The creator assumes no liability for misuse.

---

## 🤝 Contributing

Contributions welcome! Fork, create a feature branch, and submit a pull request.

---

## 📧 Contact

**Natnael Tariku**  
LinkedIn: https://www.linkedin.com/in/natnael-tariku/  
Organization: CSEC Cybersecurity Club

---

**Original Machine:** HackTheBox - MonitorsTwo  
**Happy Hacking! 🚀**
