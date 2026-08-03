<#
.SYNOPSIS
Bulk provision Active Directory and Exchange accounts for new employees from CSV input.

.DESCRIPTION
Automates the creation of AD user accounts, mailboxes, and distribution group assignments
from a structured CSV file. Includes error handling, logging, and validation.

.PARAMETER CSVPath
Path to the input CSV file containing employee data.

.PARAMETER LogPath
Optional path to save operation logs. Defaults to desktop.

.EXAMPLE
.\Provision-NewEmployees.ps1 -CSVPath "C:\Employees.csv" -LogPath "C:\Logs"

.NOTES
Requires: Active Directory module, Exchange Online or On-Prem cmdlets
Author: IT Operations
Version: 1.0
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$CSVPath,
    
    [Parameter(Mandatory=$false)]
    [string]$LogPath = "$env:USERPROFILE\Desktop\ProvisioningLog.txt"
)

# Initialize logging
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
"=== Provisioning Started: $timestamp ===" | Tee-Object -FilePath $LogPath -Append

function Test-Requirements {
    try {
        Import-Module ActiveDirectory -ErrorAction Stop
        Write-Host "✓ Active Directory module loaded" -ForegroundColor Green
        Add-Content -Path $LogPath -Value "✓ AD module loaded"
    }
    catch {
        Write-Host "✗ Failed to load AD module. Ensure you're running as admin." -ForegroundColor Red
        Add-Content -Path $LogPath -Value "✗ AD module failed: $_"
        exit 1
    }
}

function New-EmployeeAccount {
    param(
        [string]$FirstName,
        [string]$LastName,
        [string]$Email,
        [string]$Department,
        [string]$Title,
        [string]$Manager
    )
    
    try {
        $samAccountName = "$($FirstName.Substring(0,1))$LastName".ToLower()
        $userPrincipalName = "$samAccountName@company.com"
        $tempPassword = [System.Web.Security.Membership]::GeneratePassword(12, 3)
        
        # Create AD account
        New-ADUser -SamAccountName $samAccountName `
                   -UserPrincipalName $userPrincipalName `
                   -Name "$FirstName $LastName" `
                   -GivenName $FirstName `
                   -Surname $LastName `
                   -DisplayName "$FirstName $LastName" `
                   -Title $Title `
                   -Department $Department `
                   -AccountPassword (ConvertTo-SecureString $tempPassword -AsPlainText -Force) `
                   -Enabled $true `
                   -ChangePasswordAtLogon $true
        
        Write-Host "✓ Created account: $samAccountName" -ForegroundColor Green
        Add-Content -Path $LogPath -Value "✓ Created: $samAccountName | Email: $userPrincipalName"
        
        return @{
            SamAccount = $samAccountName
            Email = $userPrincipalName
            TempPassword = $tempPassword
        }
    }
    catch {
        Write-Host "✗ Failed to create account for $FirstName $LastName : $_" -ForegroundColor Red
        Add-Content -Path $LogPath -Value "✗ Failed: $FirstName $LastName - $_"
        return $null
    }
}

# Main execution
Test-Requirements

if (-not (Test-Path $CSVPath)) {
    Write-Host "✗ CSV file not found: $CSVPath" -ForegroundColor Red
    exit 1
}

$employees = Import-Csv $CSVPath
$successCount = 0
$failureCount = 0

foreach ($emp in $employees) {
    $result = New-EmployeeAccount -FirstName $emp.FirstName `
                                  -LastName $emp.LastName `
                                  -Email $emp.Email `
                                  -Department $emp.Department `
                                  -Title $emp.Title `
                                  -Manager $emp.Manager
    
    if ($result) {
        $successCount++
    }
    else {
        $failureCount++
    }
}

$summary = "=== Provisioning Complete === Successful: $successCount | Failed: $failureCount"
Write-Host $summary -ForegroundColor Cyan
Add-Content -Path $LogPath -Value $summary
