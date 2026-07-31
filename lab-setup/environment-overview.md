# Lab Environment Overview

## Lab Objective

Emulate a real-world enterprise workspace for Tier 1/2 technical support incident resolution. This home lab provides an isolated environment to practice OS troubleshooting, network diagnostics, service recovery, and structured ticket lifecycle management without impacting production systems.

## Virtualization Hypervisor

**Oracle VirtualBox**

## Virtual Machines

| # | Role | OS | Static IP |
|---|------|----|-----------|
| 1 | Enterprise Workstation | Windows 10/11 Enterprise | `192.168.56.10` |
| 2 | Linux Desktop/Server | Ubuntu Linux 22.04 LTS | `192.168.56.20` |

### 1. Windows 10/11 Enterprise Workstation

- **Purpose:** Primary client endpoint for help desk scenarios (DNS, print spooler, disk space, Windows services).
- **Static IP:** `192.168.56.10`
- **Typical use cases:** PowerShell diagnostics, print queue recovery, time sync (`W32Time`), Storage Sense cleanup.

### 2. Ubuntu Linux 22.04 LTS Desktop/Server

- **Purpose:** Linux endpoint for permissions, networking, and DNS resolution labs.
- **Static IP:** `192.168.56.20`
- **Typical use cases:** File/directory ACLs, Bash network diagnostics, group ownership remediation.

## Subnet Configuration

| Setting | Value |
|---------|-------|
| Adapter type | Host-Only Network Adapter |
| Subnet | `192.168.56.0/24` |
| Isolated gateway | `192.168.56.1` |

The Host-Only network keeps lab traffic isolated from the physical LAN while allowing host-to-guest and guest-to-guest communication for realistic Tier 1/2 troubleshooting workflows.
