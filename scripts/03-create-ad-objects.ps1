<#
.SYNOPSIS
    Idempotently provision lab Organizational Units, user accounts, and Global Security groups in lab.test.
.NOTES
    Checks existing AD objects before creating anything so re-running is safe.
    Temporary account passwords are entered interactively via Read-Host -AsSecureString (never hardcoded).
#>
[CmdletBinding()]
param(
    [string]$DomainDN = "DC=lab,DC=test",
    [string]$DomainSuffix = "lab.test"
)

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory

$departments = @(
    @{ OU = "Informatique"; Group = "GG-Informatique"; Name = "Imad IT";   Sam = "imad.it"   },
    @{ OU = "RH";           Group = "GG-RH";           Name = "Sarah RH";  Sam = "sarah.rh"  },
    @{ OU = "Finances";     Group = "GG-Finances";     Name = "Karim Fin"; Sam = "karim.fin" }
)

$tempPassword = Read-Host "Enter temporary lab password for new user accounts" -AsSecureString

foreach ($dept in $departments) {
    $ouDN = "OU=$($dept.OU),$DomainDN"

    if (-not (Get-ADOrganizationalUnit -LDAPFilter "(ou=$($dept.OU))" -SearchBase $DomainDN -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $dept.OU -Path $DomainDN
        Write-Host "[CREATED] OU: $ouDN" -ForegroundColor Green
    } else {
        Write-Host "[EXISTS]  OU: $ouDN" -ForegroundColor Yellow
    }

    if (-not (Get-ADGroup -LDAPFilter "(sAMAccountName=$($dept.Group))" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $dept.Group -SamAccountName $dept.Group -GroupScope Global -GroupCategory Security -Path $ouDN
        Write-Host "[CREATED] Group: $($dept.Group)" -ForegroundColor Green
    } else {
        Write-Host "[EXISTS]  Group: $($dept.Group)" -ForegroundColor Yellow
    }

    if (-not (Get-ADUser -LDAPFilter "(sAMAccountName=$($dept.Sam))" -ErrorAction SilentlyContinue)) {
        New-ADUser `
            -Name $dept.Name `
            -SamAccountName $dept.Sam `
            -UserPrincipalName "$($dept.Sam)@$DomainSuffix" `
            -Path $ouDN `
            -AccountPassword $tempPassword `
            -Enabled $true `
            -ChangePasswordAtLogon $true
        Write-Host "[CREATED] User: $($dept.Sam)@$DomainSuffix" -ForegroundColor Green
    } else {
        Write-Host "[EXISTS]  User: $($dept.Sam)" -ForegroundColor Yellow
    }

    $members = (Get-ADGroupMember -Identity $dept.Group).SamAccountName
    if ($members -notcontains $dept.Sam) {
        Add-ADGroupMember -Identity $dept.Group -Members $dept.Sam
        Write-Host "[ADDED]   $($dept.Sam) -> $($dept.Group)" -ForegroundColor Cyan
    }
}

Write-Host "`n=== Current Lab Directory Summary ===" -ForegroundColor Cyan
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName | Format-Table -AutoSize
Get-ADUser -Filter "SamAccountName -in 'imad.it','sarah.rh','karim.fin'" | Select-Object Name, SamAccountName, UserPrincipalName, Enabled | Format-Table -AutoSize
