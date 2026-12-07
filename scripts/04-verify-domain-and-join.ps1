<#
.SYNOPSIS
    Read-only diagnostic and validation script for both the Domain Controller (DC) and Windows 11 Client.
#>
[CmdletBinding()]
param(
    [ValidateSet("DC", "Client")]
    [string]$Mode = "DC",
    [string]$DomainName = "lab.test",
    [string]$DomainControllerIP = "192.168.50.10"
)

Write-Host "=== Host Identity ===" -ForegroundColor Cyan
Write-Host "Hostname:    $(hostname)"
Write-Host "User:        $(whoami)"
Write-Host "USERDOMAIN:  $env:USERDOMAIN"
Get-ComputerInfo | Select-Object CsDomain, CsPartOfDomain | Format-List

Write-Host "=== DNS & LDAP Reachability ===" -ForegroundColor Cyan
Resolve-DnsName -Name $DomainName -ErrorAction Continue | Format-Table -AutoSize
Resolve-DnsName -Type SRV -Name "_ldap._tcp.dc._msdcs.$DomainName" -ErrorAction Continue | Format-Table -AutoSize
Test-NetConnection -ComputerName $DomainControllerIP -Port 389 | Select-Object ComputerName, RemotePort, TcpTestSucceeded | Format-List

if ($Mode -eq "DC") {
    Import-Module ActiveDirectory
    Write-Host "=== AD DS Services & Shares ===" -ForegroundColor Cyan
    Get-Service NTDS, DNS, Netlogon | Format-Table Name, Status, StartType -AutoSize
    Get-SmbShare -Name SYSVOL, NETLOGON | Format-Table Name, Path, Description -AutoSize

    Write-Host "=== Domain & Forest Summary ===" -ForegroundColor Cyan
    Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode | Format-List
    Get-ADForest | Select-Object Name, ForestMode, Domains | Format-List
    Get-ADDomainController -Filter * | Select-Object HostName, IPv4Address, Site, IsGlobalCatalog | Format-Table -AutoSize
} else {
    Write-Host "=== Client Group Membership ===" -ForegroundColor Cyan
    whoami /groups
}
