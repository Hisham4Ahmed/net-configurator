#!/bin/bash

# ==============================================================================
# Script Name: network-configurator.sh
# Description: A shell script to configure static IPs, switch to DHCP,
#              restart network services, install SSH/TFTP, and open ports.
# Author:      Hesham Ahmed (Hisham4Ahmed@gmail.com)
# Company:     Gestell - Professional Embedded Solutions
# ==============================================================================

# Exit immediately if a command exits with a non-zero status
set -e

# Define the log file location
LOG_FILE="/var/log/network-configurator.log"

# ==============================================================================
# log
# Description: Logs a message to the console and to the log file.
# Arguments:
#   $1 - The message to log.
# ==============================================================================
log() {
    local message="$1"
    echo "[+] $message"
    echo "$(date) : $message" >> "$LOG_FILE"
}

# ==============================================================================
# error_exit
# Description: Logs an error message and exits the script with status 1.
# Arguments:
#   $1 - The error message.
# ==============================================================================
error_exit() {
    local error_message="$1"
    echo "[ERROR] $error_message"
    echo "$(date) : ERROR : $error_message" >> "$LOG_FILE"
    exit 1
}

# ==============================================================================
# check_root
# Description: Checks if the script is run with root privileges.
# ==============================================================================
check_root() {
    if [[ $EUID -ne 0 ]]; then
        error_exit "Run as root (e.g., use sudo)."
    fi
}

# ==============================================================================
# detect_distro
# Description: Detects the Linux distribution from /etc/os-release.
# ==============================================================================
detect_distro() {
    if [[ -f /etc/os-release ]]; then
        # Source the OS release file
        . /etc/os-release
        DISTRO="$ID"
    else
        error_exit "Cannot detect Linux distribution."
    fi
    log "Detected distro: $DISTRO"
}

# ==============================================================================
# install_pkg
# Description: Installs a package using the available package manager.
# Arguments:
#   $1 - The name of the package to install.
# ==============================================================================
install_pkg() {
    local pkg="$1"

    if command -v apt >/dev/null 2>&1; then
        apt update -y && apt install -y "$pkg"
    elif command -v dnf >/dev/null 2>&1; then
        dnf install -y "$pkg"
    elif command -v yum >/dev/null 2>&1; then
        yum install -y "$pkg"
    else
        error_exit "No supported package manager found (apt, dnf, yum)."
    fi
}

# ==============================================================================
# ensure_tools
# Description: Ensures necessary tools (e.g., NetworkManager) are installed.
# ==============================================================================
ensure_tools() {
    if ! command -v nmcli >/dev/null 2>&1; then
        log "nmcli not found. Installing network-manager..."
        install_pkg network-manager
    fi
}

# ==============================================================================
# select_interface
# Description: Prompts the user to select the network connection type and
#              detects an available interface of that type.
# ==============================================================================
select_interface() {
    echo "Choose connection type:"
    echo "1) Ethernet"
    echo "2) WiFi"
    read -rp "Choice (1/2): " type

    if [[ "$type" == "1" ]]; then
        IFACE=$(nmcli -t -f DEVICE,TYPE device | grep ethernet | cut -d: -f1 | head -n1)
    elif [[ "$type" == "2" ]]; then
        IFACE=$(nmcli -t -f DEVICE,TYPE device | grep wifi | cut -d: -f1 | head -n1)
    else
        error_exit "Invalid connection type choice."
    fi

    # Exit if no interface matches the chosen type
    if [[ -z "$IFACE" ]]; then
        error_exit "No matching interface found for the selected type."
    fi

    log "Selected interface: $IFACE"
}

# ==============================================================================
# validate_ip
# Description: Validates the format of an IPv4 address.
# Arguments:
#   $1 - The IP address to validate.
# Returns: 0 if valid, 1 otherwise.
# ==============================================================================
validate_ip() {
    local ip="$1"
    # Basic regex validation for IPv4 formatting
    if [[ "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
        return 0
    else
        return 1
    fi
}

# ==============================================================================
# backup_config
# Description: Backs up current network configurations before modifying them.
# ==============================================================================
backup_config() {
    mkdir -p /etc/net_backup
    
    # Using '|| true' to avoid exiting the script due to 'set -e' if files don't exist
    log "Creating network configuration backups..."
    cp -r /etc/netplan /etc/net_backup/ 2>/dev/null || true
    cp /etc/network/interfaces /etc/net_backup/ 2>/dev/null || true
    
    log "Backup completed in /etc/net_backup"
}

# ==============================================================================
# set_static_nmcli
# Description: Prompts for IP details and configures a static IP using nmcli.
# ==============================================================================
set_static_nmcli() {
    read -rp "IPv4 or IPv6 (4/6): " ipver

    if [[ "$ipver" == "4" ]]; then
        read -rp "Enter IPv4 Address: " ip_addr
        validate_ip "$ip_addr" || error_exit "Invalid IPv4 address format."

        read -rp "Prefix (e.g., 24): " prefix
        read -rp "Gateway: " gateway
        read -rp "DNS (separated by space if multiple): " dns

        log "Applying static IPv4 configuration to $IFACE..."
        nmcli con mod "$IFACE" ipv4.addresses "$ip_addr/$prefix"
        nmcli con mod "$IFACE" ipv4.gateway "$gateway"
        nmcli con mod "$IFACE" ipv4.dns "$dns"
        nmcli con mod "$IFACE" ipv4.method manual

    elif [[ "$ipver" == "6" ]]; then
        read -rp "Enter IPv6 Address: " ip_addr
        read -rp "Prefix (e.g., 64): " prefix

        log "Applying static IPv6 configuration to $IFACE..."
        nmcli con mod "$IFACE" ipv6.addresses "$ip_addr/$prefix"
        nmcli con mod "$IFACE" ipv6.method manual
    else
         error_exit "Invalid IP version selected."
    fi

    # Apply configuration and bring interface up
    nmcli con up "$IFACE"
    log "Static IP configuration applied successfully."
}

# ==============================================================================
# set_dhcp
# Description: Reverts the selected interface to DHCP configuration.
# ==============================================================================
set_dhcp() {
    log "Switching $IFACE to DHCP..."
    nmcli con mod "$IFACE" ipv4.method auto
    nmcli con up "$IFACE"
    log "Switched to DHCP successfully."
}

# ==============================================================================
# restart_network
# Description: Restarts the network service to apply pending changes.
# ==============================================================================
restart_network() {
    log "Restarting network services..."
    systemctl restart NetworkManager || systemctl restart networking
    log "Network services restarted."
}

# ==============================================================================
# install_services
# Description: Optionally installs and enables SSH and TFTP services.
# ==============================================================================
install_services() {
    read -rp "Install SSH Server? (y/n): " ssh_choice
    if [[ "${ssh_choice,,}" == "y" ]]; then
        log "Installing and enabling SSH Server..."
        install_pkg openssh-server
        systemctl enable ssh --now
    fi

    read -rp "Install TFTP Server? (y/n): " tftp_choice
    if [[ "${tftp_choice,,}" == "y" ]]; then
         log "Installing and restarting TFTP Server..."
         install_pkg tftp-hpa
         systemctl enable tftpd-hpa --now || true
         systemctl restart tftpd-hpa
    fi
}

# ==============================================================================
# open_ports
# Description: Opens the required firewall ports (22 for SSH, 69 for TFTP).
# ==============================================================================
open_ports() {
    log "Configuring firewall rules..."
    if command -v ufw >/dev/null 2>&1; then
        ufw allow 22/tcp
        ufw allow 69/udp
        log "UFW firewall rules added."
    elif command -v firewall-cmd >/dev/null 2>&1; then
        firewall-cmd --add-service=ssh --permanent
        firewall-cmd --add-port=69/udp --permanent
        firewall-cmd --reload
        log "Firewalld rules added."
    else
        log "No supported firewall (UFW/Firewalld) found. Skipping firewall config."
    fi
}

# ==============================================================================
# menu
# Description: Presents the main menu to choose between Static IP and DHCP.
# ==============================================================================
menu() {
    echo "====================================="
    echo "     Network Configuration Menu      "
    echo "====================================="
    echo "1) Set Static IP"
    echo "2) Restore DHCP"
    echo "3) Exit without changes"
    read -rp "Choice (1-3): " choice

    case "$choice" in
        1) set_static_nmcli ;;
        2) set_dhcp ;;
        3) log "Exiting normally."; exit 0 ;;
        *) error_exit "Invalid choice made in menu." ;;
    esac
}

# ==============================================================================
# main
# Description: Main logic controller orchestrating the script's functions.
# ==============================================================================
main() {
    log "Starting Network Configurator..."
    
    check_root
    detect_distro
    ensure_tools
    select_interface
    backup_config
    
    menu
    
    restart_network
    install_services
    open_ports
    
    log "Network configurator finished successfully."
    print_gestell_signature
}

# ==============================================================================
# print_gestell_signature
# Description: Displays the author/company signature upon completion.
# ==============================================================================
print_gestell_signature() {
    echo ""
    echo "================================================================"
    echo "       🚀 Network Configuration Completed Successfully!         "
    echo "         Author: Hesham Ahmed (Hisham4Ahmed@gmail.com)          "
    echo "               Developed & Powered by: Gestell                  "
    echo "================================================================"
    echo ""
}

# Execute main function
main