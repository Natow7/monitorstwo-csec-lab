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
- Linux system (Ubuntu/Debian recommended)
- Docker and Docker Compose installed
- 2GB RAM, 5GB disk space

### Deploy Lab (Choose One)

**Option 1: Simulated (Recommended)**
```bash
sudo ./deploy-lab-simulated.sh
```
✅ Works with any Docker version  
✅ Safe, no system-wide changes

**Option 2: Vulnerable Docker (Advanced)**
```bash
sudo ./deploy-lab-vulnerable.sh
```
⚠️ Downgrades Docker to 20.10.8  
⚠️ System-wide change, requires reboot

### Access
- **URL:** http://localhost:8080/cacti/
- **Credentials:** admin / admin123

---

## 📋 Attack Path Overview

```
Recon → CVE-2022-46169 RCE → Container Root → Database Dump → 
Crack Hash → SSH → Docker Escape → Host Root
```

**📖 Detailed walkthrough:** See [CHEAT-SHEET.md](CHEAT-SHEET.md)  
**🔧 Setup guide:** See [LOCAL-SETUP-GUIDE.md](LOCAL-SETUP-GUIDE.md)

---

## 🔧 Lab Management

```bash
# Reset lab (regenerates flags)
sudo ./reset-lab.sh

# Stop lab
cd lab && sudo docker-compose down

# View logs
sudo docker-compose -f lab/docker-compose.yml logs -f
```

---

## 🔐 Technical Notes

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
├── README.md                     # This file
├── CHEAT-SHEET.md                # Step-by-step exploitation guide
├── LOCAL-SETUP-GUIDE.md          # Detailed setup instructions
├── LICENSE                       # Educational use license
├── deploy-lab-simulated.sh       # Safe deployment
├── deploy-lab-vulnerable.sh      # Vulnerable Docker deployment
├── reset-lab.sh                  # Reset flags between attempts
└── lab/
    ├── docker-compose.yml        # Container orchestration
    ├── cacti/                    # Cacti web app
    └── backups/                  # Database and images
```

---

## 📚 Documentation

- **[CHEAT-SHEET.md](CHEAT-SHEET.md)** - Complete exploitation walkthrough with commands
- **[LOCAL-SETUP-GUIDE.md](LOCAL-SETUP-GUIDE.md)** - Detailed setup and troubleshooting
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
