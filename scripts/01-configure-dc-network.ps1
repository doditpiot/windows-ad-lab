<#
.SYNOPSIS
    Configure static IPv4 addressing and computer name for an isolated Windows Server lab DC.
.NOTES
    Run in an elevated PowerShell session inside an isolated VirtualBox Internal Network (LAB-AD).
    Inspect existing adapters first with Get-NetAdapter and Get-NetIPConfiguration.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ComputerName = "SRV-AD01-1",
    [string]$InterfaceAlias = "Ethernet",
    [string]$IPAddress = "192.168.50.10",
    [int]$PrefixLength = 24
)

$ErrorActionPreference = "Stop"

Write-Host "=== Current Host & Network Inventory ===" -ForegroundColor Cyan
Write-Host "Hostname: $(hostname)"
Get-NetAdapter | Format-Table Name, Status, MacAddress, LinkSpeed -AutoSize
Get-NetIPConfiguration -InterfaceAlias $InterfaceAlias | Format-List

$existingIp = Get-NetIPAddress -InterfaceAlias $InterfaceAlias -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -eq $IPAddress }

if (-not $existingIp) {
    if ($PSCmdlet.ShouldProcess($InterfaceAlias, "Assign static IPv4 $IPAddress/$PrefixLength")) {
        New-NetIPAddress -InterfaceAlias $InterfaceAlias -IPAddress $IPAddress -PrefixLength $PrefixLength | Out-Null
        Write-Host "Assigned static IPv4 $IPAddress/$PrefixLength to $InterfaceAlias" -ForegroundColor Green
    }
} else {
    Write-Host "Static IPv4 $IPAddress already configured on $InterfaceAlias" -ForegroundColor Yellow
}

if ($env:COMPUTERNAME -ne $ComputerName) {
    if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Rename computer to $ComputerName (reboot required)")) {
        Rename-Computer -NewName $ComputerName -Restart
    }
} else {
    Write-Host "Computer name is already $ComputerName" -ForegroundColor Yellow
}
