# 02 — AD DS Forest (`lab.test`), DNS, OUs & Windows 11 Domain Join

## 1. Core Concepts Applied
- **Domain Controller (DC):** Hosts the Active Directory database (`NTDS`), Kerberos KDC, and `SYSVOL`/`NETLOGON` shares.
- **Domain (`lab.test`, NetBIOS `LAB`):** Administrative, authentication, and replication boundary.
- **Forest:** Top-level security boundary sharing a common schema and automatic transitive internal trusts.
- **DSRM Password:** Directory Services Restore Mode password used strictly for offline AD recovery — never confuse it with the domain `Administrator` password.

## 2. Forest Creation & Verification (Confirmed)

Installed via Server Manager (*Add Roles and Features → Active Directory Domain Services → Promote to Domain Controller → Add a new forest: `lab.test`*) and codified reproducibly in [`scripts/02-install-adds-forest.ps1`](../scripts/02-install-adds-forest.ps1).

**Confirmed checks on `SRV-AD01-1`:**
- Domain/Forest `lab.test` active (`Get-ADDomain`, `Get-ADForest`, `Get-ADDomainController`)
- `NTDS` and `DNS` services running (`Get-Service NTDS,DNS,Netlogon`)
- `SYSVOL` and `NETLOGON` SMB shares present (`Get-SmbShare -Name SYSVOL,NETLOGON`)

---

## 3. Internal DNS Resolution & DC Discovery (Confirmed)

Clients joining `lab.test` must point their DNS exclusively to the internal DNS server hosting the `lab.test` zone (`192.168.50.10`), because public DNS resolvers have no knowledge of internal AD SRV records.

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.50.10
ipconfig /flushdns
Resolve-DnsName lab.test
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.lab.test
Test-NetConnection 192.168.50.10 -Port 389
```

**Confirmed result:** `Resolve-DnsName` used for domain lookup and **`Test-NetConnection 192.168.50.10 -Port 389`** returned **`True`**.

---

## 4. Organizational Units, Users & Security Groups (Confirmed)

| OU (`DistinguishedName`) | User Account (`SamAccountName` / UPN) | Global Security Group |
| :--- | :--- | :--- |
| `OU=Informatique,DC=lab,DC=test` | `imad.it` / `imad.it@lab.test` | `GG-Informatique` |
| `OU=RH,DC=lab,DC=test` | `sarah.rh` / `sarah.rh@lab.test` | `GG-RH` |
| `OU=Finances,DC=lab,DC=test` | `karim.fin` / `karim.fin@lab.test` | `GG-Finances` |

See idempotent provisioning template: [`scripts/03-create-ad-objects.ps1`](../scripts/03-create-ad-objects.ps1) (checks `Get-AD*` before creating objects and prompts interactively with `Read-Host -AsSecureString`).

---

## 5. Windows 11 Pro Domain Join & Real Troubleshooting Trace (Confirmed)

### Pre-Join Checklist
1. Verify Windows edition supports AD domain join (`Pro`, `Enterprise`, or `Education` — *Home* does not).
2. Confirm virtual NIC is on `LAB-AD`, static IP `192.168.50.20/24`, DNS `192.168.50.10`.
3. Verify `Resolve-DnsName lab.test`, SRV record lookup, and `TCP/389` reachability before joining.
4. Keep clock skew within Kerberos tolerance (default 5 minutes).

### Confirmed Incident — NetBIOS vs. UPN Credential Notation
- **Symptom:** The first domain join attempt on `CLIENT-01` using `LAB\Administrateur` failed.
- **Resolution:** Re-attempting with UPN format **`Administrateur@lab.test`** succeeded cleanly (without claiming NetBIOS notation is invalid in general — UPN avoided ambiguity in the observed lab context).
- **Post-join verification:** Rebooted `CLIENT-01`, signed in under *Other user* with `LAB\imad.it`, and confirmed **`whoami` → `LAB\imad.it`** (also tested privilege elevation via `runas /user:LAB\imad.it cmd`).

### Authentication Mechanics (Kerberos vs. LDAP vs. ACLs)
- **Kerberos** handles authentication (client requests a **TGT** from the KDC, then service tickets for target resources).
- **LDAP** queries directory objects (users, groups, OUs).
- **NTFS/Share ACLs** enforce authorization.
- **NTLM** remains a legacy fallback and should be minimized in modern environments.
