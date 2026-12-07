# Windows Server 2025 & Active Directory — Administration Lab

Hands-on personal laboratory documenting an isolated **Windows Server 2025 Active Directory Domain Services (`AD DS`)** forest (`lab.test`), internal DNS resolution, Organizational Units (OUs), accounts & security groups, and **Windows 11 Pro** domain join + Kerberos authentication inside VirtualBox.

> **Methodology & Transparency:** Confirmed laboratory milestones (`SRV-AD01-1` promotion, `lab.test` forest, `SYSVOL`/`NETLOGON`/`NTDS` verification, LDAP port `389`, OUs/users/groups, and `CLIENT-01` domain join with `whoami = LAB\imad.it`) are strictly separated from planned extensions (GPOs, NTFS/SMB shares, isolated DHCP, and secondary replica DC). Zero passwords, private keys, or real production credentials are stored anywhere in this repository.

---

## Isolated Network Topology (`LAB-AD` — `192.168.50.0/24`)

![Windows Server 2025 AD DS Forest & Windows 11 Client Join Topology](assets/windows-ad-topology.png)

### Lab Inventory
| Hostname | OS / Edition | Static IP | Role / Status |
| :--- | :--- | :--- | :--- |
| **`SRV-AD01-1.lab.test`** | Windows Server 2025 Standard Eval (4 GB RAM, 2 vCPU, 60 GB disk) | `192.168.50.10/24` | Primary Domain Controller (**AD DS + DNS**, `SYSVOL` & `NETLOGON` verified) |
| **`CLIENT-01.lab.test`** | Windows 11 Pro (VirtualBox VMSVGA graphics controller) | `192.168.50.20/24` | Domain-joined workstation (**Confirmed**, `whoami = LAB\imad.it`) |
| **`SRV-AD02-1.lab.test`** | Windows Server 2025 Standard Eval *(roadmap)* | `192.168.50.11/24` | Secondary replica DC for AD redundancy & `repadmin`/`dcdiag` failover drill *(to validate)* |

---

## Active Directory Structure & Access Model

![Forest lab.test — OUs, Accounts, Security Groups & AGDLP Model](assets/windows-ad-structure.png)

---

## Repository Structure

```text
windows-ad-lab/
├── README.md
├── LICENSE
├── .gitignore
├── assets/
│   ├── windows-ad-topology.png          # Isolated VirtualBox LAB-AD 192.168.50.0/24 architecture
│   └── windows-ad-structure.png         # lab.test forest, OUs, accounts, GG-* groups & AGDLP model
├── docs/
│   ├── 01-architecture-and-network.md   # Isolated VirtualBox setup, static IP, VMSVGA fix, AD ports
│   ├── 02-adds-dns-ou-join.md           # Forest promotion, DNS SRV, OU/user design, UPN join fix
│   ├── 03-gpo-ntfs-dhcp-roadmap.md      # Planned extensions: GPO/LSDOU, NTFS/SMB, DHCP & replica DC
│   └── validation-and-journal.md        # Confirmed PASS matrix vs. pending checks & screenshot slots
└── scripts/
    ├── 01-configure-dc-network.ps1      # Parameterized DC hostname & static IPv4 configuration
    ├── 02-install-adds-forest.ps1       # AD DS feature installation & lab.test forest promotion
    ├── 03-create-ad-objects.ps1         # Idempotent OU, user (SecureString), and GG-* provisioning
    ├── 04-verify-domain-and-join.ps1    # Read-only DC & client verification (DNS SRV, TCP/389, AD)
    └── 05-extension-gpo-smb-dhcp.ps1    # Optional extension: NTFS/SMB share & isolated DHCP scope
```

---

## Confirmed Lab Highlights & Troubleshooting Traces

| Area | Confirmed Result / Root-Cause Fix | Documentation |
| :--- | :--- | :--- |
| **VirtualBox Display Issue** | Windows 11 client black screen resolved by switching the VirtualBox graphics controller to **`VMSVGA`** | [docs/01-architecture-and-network.md](docs/01-architecture-and-network.md) |
| **AD DS Forest (`lab.test`)** | Promoted `SRV-AD01-1` (`192.168.50.10/24`) as DC for `lab.test` (NetBIOS `LAB`); verified active `NTDS`, `DNS`, and `SYSVOL`/`NETLOGON` shares | [docs/02-adds-dns-ou-join.md](docs/02-adds-dns-ou-join.md) |
| **DNS & LDAP Reachability** | Verified domain DNS resolution (`Resolve-DnsName`) and **`Test-NetConnection 192.168.50.10 -Port 389` → `True`** | [docs/02-adds-dns-ou-join.md](docs/02-adds-dns-ou-join.md) |
| **OUs, Accounts & Groups** | Provisioned `OU=Informatique`, `OU=RH`, `OU=Finances`, users `imad.it`, `sarah.rh`, `karim.fin`, and `GG-*` global security groups | [docs/02-adds-dns-ou-join.md](docs/02-adds-dns-ou-join.md) |
| **Windows 11 Domain Join** | Initial join using `LAB\Administrateur` failed; switching to UPN notation **`Administrateur@lab.test`** succeeded and validated domain logon (`whoami = LAB\imad.it`) | [docs/02-adds-dns-ou-join.md](docs/02-adds-dns-ou-join.md) |

---

## Quickstart (Isolated VirtualBox Lab Only)

> **Safety rule:** Always execute these scripts inside an isolated VirtualBox Internal Network (`LAB-AD`). **Never** authorize a lab DHCP server on a production or home physical LAN.

```powershell
# 1. On SRV-AD01-1 (elevated PowerShell): set static IP & rename
.\scripts\01-configure-dc-network.ps1 -ComputerName "SRV-AD01-1" -InterfaceAlias "Ethernet" -IPAddress "192.168.50.10"

# 2. Promote lab.test forest (prompts interactively for DSRM SafeModeAdministratorPassword)
.\scripts\02-install-adds-forest.ps1

# 3. Provision OUs, accounts (prompts via Read-Host -AsSecureString), and GG-* groups idempotently
.\scripts\03-create-ad-objects.ps1

# 4. Run read-only domain / client health checks
.\scripts\04-verify-domain-and-join.ps1 -Mode DC
.\scripts\04-verify-domain-and-join.ps1 -Mode Client -DomainControllerIP "192.168.50.10"
```

---

## Related Projects

- **[linux-admin-validation-lab](https://github.com/doditpiot/linux-admin-validation-lab)** — Ubuntu Server multi-NIC Netplan, Unix permissions/ACL, SSH/SCP, VPS diagnostics, and Bash/Python/pytest validation bench.
- **[proxmox-automation-lab](https://github.com/doditpiot/proxmox-automation-lab)** — Three-node nested Proxmox VE cluster with KVM/LXC, Ceph storage, HA failover, Docker Swarm, and Ansible.
- **[Portfolio](https://doditpiot.github.io/hamaili-connected-systems-portfolio/)** — Full connected systems portfolio (Embedded IoT, Networks, Linux, Windows Server/AD, DevOps, and Smart Mobility).

## Author

**Ahmed-Imad Hamaili** — [GitHub](https://github.com/doditpiot) · [LinkedIn](https://www.linkedin.com/in/imad-hamaili-66a43b327/)
