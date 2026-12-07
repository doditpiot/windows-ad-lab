<#
.SYNOPSIS
    Install AD DS + Management Tools and promote a new Active Directory forest (lab.test).
.NOTES
    Run as Administrator on SRV-AD01-1 after configuring a static IP (192.168.50.10/24).
    No passwords are stored in this script; Install-ADDSForest prompts interactively for DSRM.
#>
[CmdletBinding()]
param(
    [string]$DomainName = "lab.test",
    [string]$NetbiosName = "LAB"
)

$ErrorActionPreference = "Stop"

Write-Host "Installing AD-Domain-Services and management tools..." -ForegroundColor Cyan
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

Write-Host "Promoting new forest '$DomainName' (NetBIOS: '$NetbiosName') with integrated DNS..." -ForegroundColor Cyan
Write-Host "You will be prompted securely for the DSRM (Directory Services Restore Mode) password." -ForegroundColor Yellow

Import-Module ADDSDeployment
Install-ADDSForest `
    -DomainName $DomainName `
    -DomainNetbiosName $NetbiosName `
    -InstallDns:$true `
    -Force:$true
