<div align="center">

# Static IP & Network Configurator

**Static IP & Network Configurator — User Guide**

_Author: Hesham Ahmed_

_Developed under Gestell Company - Professional Embedded Solutions_

<br/>

![Status](https://img.shields.io/badge/Status-Released-brightgreen) ![Category](https://img.shields.io/badge/Category-Networking-blue) ![Version](https://img.shields.io/badge/Version-1.1-lightgrey) ![License](https://img.shields.io/badge/License-Gestell-orange) ![Type](https://img.shields.io/badge/Type-Bash__Script-brightgreen)

</div>

---

## 📋 Table of Contents

- [🤔 The Problem](#-the-problem)
- [💡 The Solution](#-the-solution)
- [🚀 How to Use — One-Liner](#-how-to-use--one-liner)
- [🛡️ Safety First — Automatic Backup](#️-safety-first--automatic-backup)
- [✨ Features](#-features)
- [⚙️ Prerequisites](#️-prerequisites)
- [⚠️ Warning](#️-warning)
- [📞 Support & Contact](#-support--contact)
- [📄 Document Control](#-document-control)

---

## 🤔 The Problem

Every Embedded engineer working on Ubuntu has been through this:

- You plug in a **Raspberry Pi** or **BeagleBone** and need a Static IP for TFTP or NFS to work.
- You waste **15 minutes** every time editing `netplan` or running `nmcli` manually — and you keep forgetting the exact syntax or flags.
- You mess up the configuration and **lose connectivity** — sometimes even **locking yourself out** if you're working remotely over SSH.
- If you have multiple boards, you repeat the same tedious steps every single time for something that should take seconds.

> **Bottom line:** Manually configuring IPs in Ubuntu is repetitive, error-prone, and time-consuming — there's no reason to keep doing it by hand.

---

## 💡 The Solution

`network-configurator.sh` — A single Bash script that handles everything you need in **under a minute**:

| Step | What Happens Automatically |
| --- | --- |
| **1. Detection** | Detects your Linux distribution (Ubuntu, Fedora, CentOS) and the appropriate package manager |
| **2. Backup** | Creates a full backup of all current network configuration files **before any modification** |
| **3. Interface Selection** | Lists available interfaces (Ethernet / WiFi) and lets you choose |
| **4. IP Configuration** | Asks you: Static IP (IPv4 or IPv6) or revert to DHCP? — then configures everything via `nmcli` |
| **5. Services** | Optionally installs and enables SSH Server and/or TFTP Server |
| **6. Firewall** | Opens the required ports (22/tcp for SSH, 69/udp for TFTP) on `ufw` or `firewalld` |

> **In short:** Instead of opening 5 terminals and typing 10 commands — run one script and you're done.

---

## 🚀 How to Use — One-Liner

```bash
sudo bash network-configurator.sh
```

> **That's it.** The script will walk you through everything step-by-step via an Interactive Menu.

<details>
<summary>📖 First Time Setup</summary>

<br/>

```bash
# 1. Clone the repo
git clone https://github.com/gestell-company/Static_IP_AND_Network_Configurator.git

# 2. Navigate to the directory
cd Static_IP_AND_Network_Configurator

# 3. Make it executable
chmod +x network-configurator.sh

# 4. Run it
sudo bash network-configurator.sh
```

</details>

---

## 🛡️ Safety First — Automatic Backup

> [!IMPORTANT]
> This script **does not blindly modify your system** — it protects it before touching anything.

**Before any network changes are made**, the script automatically performs the following:

```
📁 /etc/net_backup/
├── 📂 netplan/          ← Full copy of /etc/netplan
└── 📄 interfaces        ← Copy of /etc/network/interfaces
```

| Behavior | Details |
| --- | --- |
| **When does the backup happen?** | Automatically — **before any modification** is applied |
| **Where is it stored?** | `/etc/net_backup/` |
| **What gets backed up?** | `netplan` config files + `interfaces` file |
| **What if a file doesn't exist?** | The script gracefully skips it — no crash, no error |

**If anything goes wrong**, you can restore your previous configuration:

```bash
# Restore netplan backup
sudo cp -r /etc/net_backup/netplan/* /etc/netplan/

# Restore interfaces backup
sudo cp /etc/net_backup/interfaces /etc/network/interfaces

# Restart networking
sudo systemctl restart NetworkManager
```

> [!TIP]
> This backup is **not optional** — it runs every single time. Because an engineer who protects the system before modifying it is the engineer people trust.

---

## ✨ Features

- **Robust Error Handling**: Uses `set -e` accompanied by a custom `error_exit` function to prevent silent and catastrophic configuration failures.
- **Logging**: Keeps an execution log at `/var/log/network-configurator.log`. You can tail this file to view past actions:
  ```bash
  cat /var/log/network-configurator.log
  ```
- **Consistent Code Quality**: Written with safe variable expansions, input validation (e.g. IPv4 regex checking), proper commenting, and standard casing.
- **Multi-Distro Support**: Works on Debian/Ubuntu (APT), RHEL/CentOS/Fedora (DNF/YUM) out of the box.

---

## ⚙️ Prerequisites

- Runs on any Linux system with `bash`.
- Requires `root` or `sudo` privileges.

---

## ⚠️ Warning

> [!CAUTION]
> Modifying network rules directly may disconnect your working session if you are executing this remotely over SSH. Always ensure you configure the correct interface and confirm physical or out-of-band access when updating critical networking configurations.

---

## 📞 Support & Contact

**Author Information**:

- **Author**: Hesham Ahmed
- **Email**: Hisham4Ahmed@gmail.com

**Document Information**:

- **Document Name**: _Static IP & Network Configurator — User Guide_
- **Document Reference**: _README-SINC-001_
- **Development Company**: Gestell - Professional Embedded Solutions

**Company Support**: _support@gestell.com_

**LinkedIn Company Page**: https://www.linkedin.com/company/gestell-company

---

## 📄 Document Control

| Attribute            | Value                                      |
| -------------------- | ------------------------------------------ |
| **Document Type**    | User Guide (README)                        |
| **Document ID**      | README-SINC-001-R02                        |
| **Document Status**  | Released                                   |
| **Document Version** | 1.1                                        |
| **Created Date**     | 2026-04-08                                 |
| **Last Updated**     | 2026-04-09                                 |
| **Prepared By**      | Hesham Ahmed — Gestell Engineering Team     |

### Revision History

| Version | Date       | Author              | Description of Change                                                  |
| ------- | ---------- | ------------------- | ---------------------------------------------------------------------- |
| 0.1     | 2026-04-08 | Hesham Ahmed | Initial draft — core script documentation                              |
| 1.0     | 2026-04-09 | Hesham Ahmed | Standardized documentation format aligned with Gestell template        |
| 1.1     | 2026-04-09 | Hesham Ahmed | Added Problem/Solution/One-Liner/Safety sections for clarity           |

---

<div align="center">

**Built with ❤️ by Gestell Team**

_Empowering the next generation of embedded systems engineers_

**Copyright © 2026 Gestell Company - All Rights Reserved**

</div>
