# 03 — Planned Extensions Roadmap: GPO, NTFS/SMB, DHCP & Replica DC

> **Honesty & Status Notice:** All procedures in this document represent **studied administration concepts and scripted lab extensions ready to execute and validate** inside VirtualBox. None of these items are claimed as already verified with captured lab screenshots.

---

## 1. Group Policy (`GPMC`) & RSAT

- **Core consoles:** `gpmc.msc` (Group Policy Management), `dsa.msc` (AD Users & Computers), `dnsmgmt.msc` (DNS), `eventvwr.msc` (Event Viewer).
- **Precedence order (`LSDOU`):** **L**ocal → **S**ite → **D**omain → **O**U (last applied wins unless *Enforced* or *Block Inheritance* is configured, subject to security filtering and WMI filters).
- **Key distinction:** Domain password policies are configured at the **Domain** level (Default Domain Policy) or via **Fine-Grained Password Policies (PSOs)** — linking a plain GPO to an OU does not override domain account password complexity.

### Planned Exercise (`GPO-Lock-Informatique`)
1. Create `GPO-Lock-Informatique` in `gpmc.msc` and link it to `OU=Informatique,DC=lab,DC=test`.
2. Configure an observable user/computer policy (e.g., interactive session lock timeout).
3. Validate on `CLIENT-01` under `LAB\imad.it` vs. a non-IT account (`LAB\sarah.rh`):
   ```powershell
   gpupdate /force
   gpresult /r
   New-Item -ItemType Directory -Path C:\Temp -Force
   gpresult /h C:\Temp\rapport-gpo.html
   ```

---

## 2. NTFS Permissions, SMB Share & AGDLP Model

Effective remote access over SMB is the **most restrictive intersection** of Share permissions and NTFS ACLs, respecting inheritance and explicit `Deny` precedence.

- **AGDLP best practice:** **A**ccounts (`imad.it`) → **G**lobal Security Groups (`GG-Informatique`) → **D**omain **L**ocal Groups (`DL-Share-IT-Modify`) → NTFS **P**ermissions.
- Scripted exercise in [`scripts/05-extension-gpo-smb-dhcp.ps1`](../scripts/05-extension-gpo-smb-dhcp.ps1): create `C:\Shares\IT`, grant `LAB\GG-Informatique:(OI)(CI)M` via `icacls`, share as `\\SRV-AD01-1\IT`, and test read/write access with `LAB\imad.it` vs. access denied for `LAB\sarah.rh`.

---

## 3. Isolated Windows DHCP Server (`LAB-AD` Only)

- **DORA flow:** `Discover → Offer → Request → Acknowledge` (`UDP 67/68`).
- **Scope design:** Dynamic pool `192.168.50.100 – 192.168.50.150/24` (keeping static infrastructure `.10`, `.11`, `.20` outside the pool), DNS option `192.168.50.10`, DNS domain `lab.test`, and **no phantom default gateway** on the isolated subnet.
- **Safety warning:** Never authorize a lab DHCP server on a bridged or physical LAN without explicit authorization.

---

## 4. Secondary Domain Controller & AD Replication (`SRV-AD02-1`)

To evaluate high availability and directory replication:
1. Provision `SRV-AD02-1` with static IP `192.168.50.11/24` and DNS pointing to `192.168.50.10`.
2. Join `lab.test`, install `AD-Domain-Services`, and promote via *Add a domain controller to an existing domain*.
3. Validate replication, FSMO role holders, and logon continuity during a controlled shutdown of `SRV-AD01-1`:
   ```powershell
   Get-ADDomainController -Filter *
   repadmin /replsummary
   repadmin /showrepl
   dcdiag
   netdom query fsmo
   ```

> **Critical rule:** AD multi-DC replication provides **availability**, **not backup** — accidental object deletion replicates across all DCs almost immediately unless protected by AD Recycle Bin and offline system-state backups.
