# Validation Matrix & Lab Journal (`lab.test`)

Every check below separates **Confirmed** lab executions from **Pending Extensions** to be executed and screenshot-captured in VirtualBox.

| # | Check / Milestone | Status | Confirmed Trace / Expected Outcome | Screenshot Slot |
| :-: | :--- | :---: | :--- | :--- |
| 01 | Isolated VirtualBox `LAB-AD` network (`192.168.50.0/24`) | **Confirmed** | `SRV-AD01-1` (`192.168.50.10/24`), `CLIENT-01` (`192.168.50.20/24`), VMSVGA display fix applied on Windows 11 client | `evidence/01-vm-network.png` |
| 02 | AD DS & DNS installation (`lab.test` / `LAB`) | **Confirmed** | `SRV-AD01-1` promoted; `NTDS`, `DNS`, `SYSVOL`, and `NETLOGON` verified active | `evidence/02-dc-sysvol-netlogon.png` |
| 03 | Internal DNS & LDAP connectivity (`TCP/389`) | **Confirmed** | `Resolve-DnsName` used; `Test-NetConnection 192.168.50.10 -Port 389` returned **`True`** | `evidence/03-dns-ldap-389.png` |
| 04 | OUs, Accounts & Global Groups | **Confirmed** | `OU=Informatique`, `OU=RH`, `OU=Finances`; users `imad.it`, `sarah.rh`, `karim.fin`; `GG-*` groups created | `evidence/04-ad-ous-users-groups.png` |
| 05 | Windows 11 domain join & Kerberos logon | **Confirmed** | Resolved initial `LAB\Administrateur` failure via UPN `Administrateur@lab.test`; confirmed `whoami = LAB\imad.it` | `evidence/05-client-join-whoami.png` |
| 06 | GPO (`GPO-Lock-Informatique`) & `gpresult /h` | **To Validate** | Link GPO to `OU=Informatique`, verify differential application between `imad.it` and `sarah.rh` | `evidence/06-gpo-gpresult.png` |
| 07 | NTFS & SMB share (`\\SRV-AD01-1\IT`) | **To Validate** | Verify write access for `GG-Informatique` and access denied for non-members | `evidence/07-ntfs-smb-access.png` |
| 08 | RSAT remote management from workstation | **To Validate** | Install RSAT tools on authorized admin station and verify remote AD/DNS/GPO access | `evidence/08-rsat-console.png` |
| 09 | Isolated Windows DHCP scope (`.100–.150`) | **To Validate** | Authorize DHCP in AD (`LAB-AD` only), capture valid lease via `Get-DhcpServerv4Lease` | `evidence/09-dhcp-lease.png` |
| 10 | Secondary Replica DC (`SRV-AD02-1`) & failover | **To Validate** | Promote `.11`, verify `repadmin /replsummary`, `dcdiag`, `netdom query fsmo`, and controlled DC1 stop test | `evidence/10-dc2-replication.png` |

## Incident Log (Confirmed)

1. **Windows 11 Client Black Screen in VirtualBox**
   - **Fix:** Switched VirtualBox VM graphics controller to **`VMSVGA`**.
2. **Domain Join Authentication Failure (`LAB\Administrateur`)**
   - **Fix:** Retried domain join with full UPN credential **`Administrateur@lab.test`**; join succeeded and domain logon verified (`whoami = LAB\imad.it`).
