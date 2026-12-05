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

**Option 1: Simulated Mode (Recommended)**
```bash
cd /path/to/monitorstwo-csec-lab
sudo ./scripts/deploy-lab-simulated.sh
```
✅ Works with **any Docker version** (20.x, 28.x, etc.)  
✅ No system-wide changes  
✅ Safe for any environment

**Option 2: Vulnerable Docker Mode (Advanced)**
```bash
sudo ./scripts/deploy-lab-vulnerable.sh
```
⚠️ Downgrades Docker to vulnerable 20.10.8  
⚠️ System-wide change, requires reboot  
⚠️ Use only on dedicated lab machines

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
```bash
sudo ./scripts/start-lab.sh
```
Starts the containers if they were stopped.

### Stop Lab
```bash
sudo ./scripts/stop-lab.sh
```
Stops containers without removing them (data preserved).

### Reset Lab (Between Users/Attempts)
```bash
sudo ./scripts/reset-lab.sh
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

### Two Deployment Modes

| Mode | Docker Version | Safety | Realism |
|------|----------------|--------|---------|
| **Simulated** | Any (20.x, 28.x) | ✅ No system changes | Functionally identical |
| **Vulnerable** | Downgrade to 20.10.8 | ⚠️ System-wide | Authentic CVE |

Both modes teach the same techniques. Simulated is recommended for most users.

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
│   ├── deploy-lab-simulated.sh   # Safe deployment (any Docker)
│   ├── deploy-lab-vulnerable.sh  # Vulnerable Docker deployment
│   ├── start-lab.sh              # Start containers after deployment
│   ├── stop-lab.sh               # Stop containers
│   └── reset-lab.sh              # Reset flags between attempts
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
