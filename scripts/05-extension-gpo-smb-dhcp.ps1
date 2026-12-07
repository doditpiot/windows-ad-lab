<#
.SYNOPSIS
    OPTIONAL EXTENSION TEMPLATE — NTFS/SMB share (\\SRV-AD01-1\IT) and isolated LAB-AD DHCP scope.
.NOTES
    Status: Planned lab extension (to validate in an isolated VirtualBox Internal Network ONLY).
    NEVER run the DHCP section on a bridged or production LAN.
#>
[CmdletBinding()]
param(
    [switch]$CreateITShare,
    [switch]$ConfigureIsolatedDhcp,
    [string]$DomainControllerFqdn = "srv-ad01-1.lab.test",
    [string]$DomainControllerIP = "192.168.50.10",
    [string]$DomainName = "lab.test"
)

$ErrorActionPreference = "Stop"

if ($CreateITShare) {
    $sharePath = "C:\Shares\IT"
    New-Item -ItemType Directory -Path $sharePath -Force | Out-Null

    # Grant Modify rights to GG-Informatique with object/container inheritance
    icacls $sharePath /grant "LAB\GG-Informatique:(OI)(CI)M"

    if (-not (Get-SmbShare -Name "IT" -ErrorAction SilentlyContinue)) {
        New-SmbShare -Name "IT" -Path $sharePath -ChangeAccess "LAB\GG-Informatique"
    }
    Get-SmbShareAccess -Name "IT" | Format-Table -AutoSize
}

if ($ConfigureIsolatedDhcp) {
    Write-Warning "Ensure this VM is attached ONLY to the isolated VirtualBox Internal Network (LAB-AD)."
    Install-WindowsFeature -Name DHCP -IncludeManagementTools
    Add-DhcpServerInDC -DnsName $DomainControllerFqdn -IPAddress $DomainControllerIP

    # Exclude static infrastructure (.10, .11, .20) by scoping dynamic leases to .100-.150
    Add-DhcpServerv4Scope `
        -Name "LAB-AD-Clients" `
        -StartRange 192.168.50.100 `
        -EndRange 192.168.50.150 `
        -SubnetMask 255.255.255.0

    Set-DhcpServerv4OptionValue `
        -ScopeId 192.168.50.0 `
        -DnsServer $DomainControllerIP `
        -DnsDomain $DomainName

    Get-DhcpServerv4Scope | Format-Table -AutoSize
}

if (-not $CreateITShare -and -not $ConfigureIsolatedDhcp) {
    Write-Host "Specify -CreateITShare and/or -ConfigureIsolatedDhcp to execute an extension." -ForegroundColor Yellow
}
