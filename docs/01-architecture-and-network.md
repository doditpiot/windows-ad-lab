# 01 — VirtualBox Isolation, Host Sizing & Network Design

## 1. Host & VM Allocation

Built on a 16 GB RAM physical host running VirtualBox with an **Internal Network (`LAB-AD`)** so Active Directory DNS and future DHCP tests remain strictly isolated from the physical LAN:

```text
Physical Host (16 GB RAM) / VirtualBox
└── Internal Network: LAB-AD (192.168.50.0/24 — isolated, no external gateway needed)
    ├── SRV-AD01-1   192.168.50.10/24   Windows Server 2025 Std Eval (4 GB RAM, 2 vCPU, 60 GB) — AD DS + DNS
    ├── CLIENT-01    192.168.50.20/24   Windows 11 Pro (DNS -> 192.168.50.10) — Domain Member
    └── SRV-AD02-1   192.168.50.11/24   Windows Server 2025 Std Eval — Secondary Replica DC (planned extension)
```

> **Design rule:** An isolated single-subnet AD lab does not require a default gateway when no external internet routing is intended. What AD *strictly* requires is a **static IP on the DC** and **consistent internal DNS resolution** on every client.

---

## 2. Initial Host Preparation & Confirmed VirtualBox Fix

1. Create clean VirtualBox snapshots immediately after base OS installation and before promoting AD DS.
2. Rename `SRV-AD01-1` and assign static IPv4 `192.168.50.10/24` before installing `AD-Domain-Services`.
3. **Confirmed incident (Windows 11 client black screen):** During setup, `CLIENT-01` booted to a black display; switching the VirtualBox graphics controller to **`VMSVGA`** resolved the display issue (exact optimal setting varies by VirtualBox / guest additions version).

### Baseline Inspection Commands
```powershell
hostname
Get-ComputerInfo | Select-Object CsName, WindowsProductName, OsVersion
Get-NetAdapter
Get-NetIPConfiguration
ipconfig /all
slmgr /xpr
Get-Service
Get-WindowsFeature | Where-Object Installed
```

---

## 3. Core Active Directory Network Flows

When diagnosing domain join or logon issues, **ICMP ping alone is never sufficient** — clients must resolve internal DNS `SRV` records and reach AD service ports:

| Protocol / Service | Port | Purpose in `lab.test` |
| :--- | :---: | :--- |
| **DNS** | `UDP/TCP 53` | Domain & `_msdcs` SRV record resolution |
| **Kerberos** | `UDP/TCP 88` | Ticket-Granting Ticket (TGT) & service ticket authentication |
| **LDAP** *(LDAPS)* | `TCP/UDP 389` *(636)* | Directory queries & DC discovery |
| **SMB** | `TCP 445` | `SYSVOL` / `NETLOGON` GPO retrieval and file shares |

*(Note: Full enterprise AD deployments also use RPC Endpoint Mapper `135`, Global Catalog `3268`, and dynamic RPC high ports.)*
