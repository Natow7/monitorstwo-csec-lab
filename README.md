# MonitorsTwo CSEC Lab

[![License: Educational](https://img.shields.io/badge/License-Educational%20Use-blue.svg)](LICENSE)
[![Docker](https://img.shields.io/badge/Docker-Required-2496ED?logo=docker&logoColor=white)](https://www.docker.com/)
[![Windows](https://img.shields.io/badge/OS-Windows%20%7C%20Linux-0078D4?logo=windows&logoColor=white)](https://www.docker.com/products/docker-desktop/)

**Created by:** [Natnael Tariku](https://www.linkedin.com/in/natnael-tariku/) | CSEC Cybersecurity Club

A complete penetration testing lab replicating HackTheBox MonitorsTwo. Practice web exploitation, container escapes, and privilege escalation in a safe, isolated environment.

## 🎓 Purpose & Learning Objectives

This lab is designed for **cybersecurity students, ethical hackers, and security professionals** to gain hands-on experience with real-world attack vectors in a controlled environment. Perfect for:

- **Security Training** - Practice offensive security techniques safely
- **CTF Preparation** - Build skills for capture-the-flag competitions
- **Skill Development** - Learn container security and exploitation chains
- **Team Workshops** - Run guided penetration testing sessions
- **Interview Prep** - Demonstrate practical offensive security knowledge

**Why This Lab?**
- ✅ **Realistic Environment** - Mirrors production vulnerabilities
- ✅ **Complete Attack Chain** - From reconnaissance to full compromise
- ✅ **Self-Contained** - Runs entirely on Docker, no cloud needed
- ✅ **Repeatable** - Reset and practice multiple times
- ✅ **Educational Focus** - Detailed walkthrough included

---

## 🎯 What You'll Learn

**Complete Attack Chain:**
```
Reconnaissance → Web Exploitation → Container Root → Database Access → 
Credential Cracking → Lateral Movement → Container Escape → Host Root
```

**Skills & Techniques:**
- **Web Exploitation** - CVE-2022-46169 (Cacti RCE)
- **Container Escape** - SUID exploitation & Docker CVE-2021-41091
- **Privilege Escalation** - Database enumeration & credential cracking
- **Network Pivoting** - Container-to-host exploitation
- **Full System Compromise** - Web shell to host root access

**Real-World CVEs:**
- CVE-2022-46169: Cacti ≤ 1.2.22 Unauthenticated RCE
- CVE-2021-41091: Docker < 20.10.9 Privilege Escalation

**🏁 Capture 2 CSEC flags!** | **📖 Full walkthrough:** [CHEAT-SHEET.md](CHEAT-SHEET.md)

---

## 🚀 Quick Start

### Prerequisites

**Windows:**
- Docker Desktop installed ([Download](https://www.docker.com/products/docker-desktop/))
- 2GB RAM, 5GB disk space

**Linux:**
- Docker & Docker Compose installed
- 2GB RAM, 5GB disk space

### Deploy Lab

**Windows (Simulated Mode Only):**
```cmd
cd C:\path\to\monitorstwo-csec-lab
.\scripts\windows\deploy-lab-simulated.bat
```
✅ Works with any Docker version  
✅ Teaches identical techniques  
⚠️ Vulnerable mode not available on Windows (Docker runs in WSL2)

**Linux (Both Modes Available):**

*Simulated (Recommended):*
```bash
cd /path/to/monitorstwo-csec-lab
sudo ./scripts/linux/deploy-lab-simulated.sh
```

*Vulnerable (Advanced):*
```bash
sudo ./scripts/linux/deploy-lab-vulnerable.sh
```
⚠️ Downgrades Docker to 20.10.8 system-wide

### Access Lab
- **URL:** http://localhost:8080/cacti/ (or `http://<your-LAN-IP>:8080/cacti/` for attendees on the same network — find your IP with `ipconfig` on Windows or `ip a` on Linux)
- **Login:** admin / admin
- **Note:** Cacti forces a password change on first login. You can set a new password OR simply re-enter `admin` to keep it the same.
- **Wait 60-90 seconds** for full initialization
- **Windows:** the first time the container exposes port 8080, Windows Defender Firewall may prompt to allow it — choose "Allow access" (at least for Private networks) so club members' laptops can reach it

---

## 🔧 Lab Management

| Action | Windows | Linux |
|--------|---------|-------|
| **Start** | `.\scripts\windows\start-lab.bat` | `sudo ./scripts/linux/start-lab.sh` |
| **Stop** | `.\scripts\windows\stop-lab.bat` | `sudo ./scripts/linux/stop-lab.sh` |
| **Reset** | `.\scripts\windows\reset-lab.bat` | `sudo ./scripts/linux/reset-lab.sh` |

---

## 🛠️ Troubleshooting

### Can't connect to http://localhost:8080/cacti/
```bash
# Check containers are running
docker ps

# Restart containers
cd lab
docker-compose restart  # Windows: without sudo
```

### Exploit not working
- Use Docker bridge IP `172.22.0.1` instead of `127.0.0.1`
- Find IP: `docker network inspect htb-monitorstwo-lab_cacti_net | grep Gateway`

### Windows: Scripts won't run
- Run Command Prompt as Administrator
- Ensure Docker Desktop is running

---

## 📂 Repository Structure

```
├── README.md                     # Quick start guide
├── CHEAT-SHEET.md                # Complete exploitation walkthrough
├── LICENSE                       # Educational use terms
├── scripts/
│   ├── windows/                  # Windows batch scripts (.bat)
│   │   ├── deploy-lab-simulated.bat
│   │   ├── deploy-lab-vulnerable.bat (redirects to simulated)
│   │   ├── start-lab.bat
│   │   ├── stop-lab.bat
│   │   └── reset-lab.bat
│   └── linux/                    # Linux shell scripts (.sh)
│       ├── deploy-lab-simulated.sh
│       ├── deploy-lab-vulnerable.sh
│       ├── start-lab.sh
│       ├── stop-lab.sh
│       └── reset-lab.sh
└── lab/
    ├── docker-compose.yml        # Container orchestration
    └── cacti/                    # Cacti Dockerfile & configs
```

---

## � Technical Details

### Cross-Platform Support

| Platform | Scripts | Requirements |
|----------|---------|--------------|
| **Windows** | .bat files | Docker Desktop, WSL2 |
| **Linux** | .sh files | Docker, Docker Compose |

### Credentials

| Service | Username | Password |
|---------|----------|----------|
| Cacti Web | admin | admin |
| MySQL | root | root_cacti |
| SSH (marcus) | marcus | funkymonkey |

### CVE Information

- **CVE-2022-46169** - Cacti ≤ 1.2.22 Unauthenticated RCE
- **CVE-2021-41091** - Docker < 20.10.9 Privilege Escalation

---

## ⚖️ Legal Disclaimer

**Educational purposes only.** Use only on systems you own or have explicit permission to test. Creator assumes no liability for misuse.

---

## 📧 Contact

**Natnael Tariku**  
LinkedIn: https://www.linkedin.com/in/natnael-tariku/  
Organization: CSEC Cybersecurity Club

**Original Machine:** HackTheBox - MonitorsTwo  
**Happy Hacking! 🚀**
