<div align="center">

# Static IP & Network Configurator

**Static IP & Network Configurator — User Guide**

_Author: Hesham Ahmed_

_Developed under Gestell Company - Professional Embedded Solutions_

<br/>

![Status](https://img.shields.io/badge/Status-Released-brightgreen) ![Category](https://img.shields.io/badge/Category-Networking-blue) ![Version](https://img.shields.io/badge/Version-1.0-lightgrey) ![License](https://img.shields.io/badge/License-Gestell-orange) ![Type](https://img.shields.io/badge/Type-Bash__Script-brightgreen)

</div>

---

## 📋 Table of Contents

- [📖 Introduction](#-introduction)
- [✨ Features](#-features)
- [⚙️ Prerequisites](#️-prerequisites)
- [🚀 Usage](#-usage)
- [⚠️ Warning](#️-warning)
- [📞 Support & Contact](#-support--contact)
- [📄 Document Control](#-document-control)

---

## 📖 Introduction

`network-configurator.sh` is an interactive bash script designed to simplify network management on Linux systems. It supports Debian/Ubuntu (APT), RHEL/CentOS/Fedora (DNF/YUM) distributions and provides an interactive interface for performing the following tasks:

1. **Configuring Static IP or DHCP:** Switch between static IP assignment and DHCP via NetworkManager (`nmcli`).
2. **Backing up Existing Network Configurations:** Creates a backup of `/etc/netplan` and `/etc/network/interfaces` in `/etc/net_backup` to ensure you can revert anytime.
3. **Automated Package Checking:** Ensures essential tools such as `network-manager` are installed.
4. **Service Installations:** Optionally installs and starts **SSH** and **TFTP** servers based on user selections.
5. **Firewall Settings Management:** Automatically opens ports for SSH (`22/tcp`) and TFTP (`69/udp`) if standard firewalls (`ufw` or `firewalld`) are installed.

---

## ✨ Features

- **Robust Error Handling**: Uses `set -e` accompanied by a custom `error_exit` function to prevent silent and catastrophic configuration failures.
- **Logging**: Keeps an execution log at `/var/log/network-configurator.log`. You can tail this file to view past actions:
  ```bash
  cat /var/log/network-configurator.log
  ```
- **Consistent Code Quality**: Written with safe variable expansions, input validation (e.g. IPv4 regex checking), proper commenting, and standard casing.

---

## ⚙️ Prerequisites

- Runs on any Linux system with `bash`.
- Requires `root` or `sudo` privileges.

---

## 🚀 Usage

1. **Make the script executable:**
   ```bash
   chmod +x network-configurator.sh
   ```

2. **Run the script with root privileges:**
   ```bash
   sudo ./network-configurator.sh
   ```

3. **Follow the Interactive Prompts:**
   The script will guide you through:
   - Selecting the interface connection type (Ethernet or WiFi).
   - Choosing to set a Static IP (IPv4 or IPv6) or resolving to automatic DHCP.
   - Deciding to enable networking services like SSH and TFTP.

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
| **Document ID**      | README-SINC-001-R01                        |
| **Document Status**  | Released                                   |
| **Document Version** | 1.0                                        |
| **Created Date**     | 2026-04-08                                 |
| **Last Updated**     | 2026-04-09                                 |
| **Prepared By**      | Hesham Ahmed — Gestell Engineering Team     |

### Revision History

| Version | Date       | Author              | Description of Change                                                  |
| ------- | ---------- | ------------------- | ---------------------------------------------------------------------- |
| 0.1     | 2026-04-08 | Hesham Ahmed | Initial draft — core script documentation                              |
| 1.0     | 2026-04-09 | Hesham Ahmed | Standardized documentation format aligned with Gestell template        |

---

<div align="center">

**Built with ❤️ by Gestell Team**

_Empowering the next generation of embedded systems engineers_

**Copyright © 2026 Gestell Company - All Rights Reserved**

</div>
