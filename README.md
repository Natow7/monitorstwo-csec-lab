# MonitorsTwo - CSEC Cybersecurity Lab

**Created by:** [Natnael Tariku](https://www.linkedin.com/in/natnael-tariku/) | CSEC Cybersecurity Club

A complete HackTheBox MonitorsTwo recreation for penetration testing training.

---

## 🎯 What You'll Learn

- Web exploitation (CVE-2022-46169 - Cacti RCE)
- Container privilege escalation (SUID)
- Database enumeration & password cracking
- Docker escape (CVE-2021-41091)
- Full system compromise

## 🚀 Quick Start

```bash
sudo ./deploy-lab.sh

## 🔐 Technical Note: Docker Vulnerability

### CVE-2021-41091 Explanation

This lab exploits **CVE-2021-41091**, a privilege escalation vulnerability in Docker Engine.

**Affected Versions:** Docker < 20.10.9
**CVE Details:** https://nvd.nist.gov/vuln/detail/CVE-2021-41091

### Deployment Options

**Option 1: Standard (Simulated) - Recommended**

Works on any Docker version. Run:
```bash
sudo ./deploy-lab.sh

### Real Vulnerable Environment (Advanced)

**Want the authentic vulnerable Docker experience?**

Use the **`optional-vulnerable-docker.sh`** script to downgrade your Docker to version 20.10.8:

```bash
sudo ./optional-vulnerable-docker.sh
