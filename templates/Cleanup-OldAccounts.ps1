<#
.SYNOPSIS
Identify and disable inactive Active Directory accounts based on logon history.

.DESCRIPTION
Scans AD for accounts with no logon activity within a specified period. Disables
inactive accounts, moves them to archive OU, and logs actions for audit purposes.

.PARAMETER InactiveDays
Number of days without logon before account is considered inactive. Default: 30

.PARAMETER ArchiveOU
Distinguished Name of OU where inactive accounts are moved. 
Example: "OU=Inactive,OU=Users,DC=company,DC=com"

.PARAMETER LogPath
Path for operation logs. Defaults to desktop.

.EXAMPLE
.\Cleanup-OldAccounts.ps1 -InactiveDays 30 -ArchiveOU "OU=Inactive,OU=Users,DC=company,DC=com"

.NOTES
Requires: Active Directory module, admin privileges
Author: IT Operations
Version: 1.0
#>

param(
    [Parameter(Mandatory=$false)]
    [int]$InactiveDays = 30,
    
    [Parameter(Mandatory=$false)]
    [string]$ArchiveOU = "OU=Inactive,OU=Users,DC=company,DC=com",
    
    [Parameter(Mandatory=$false)]
    [string]$LogPath = "$env:USERPROFILE\Desktop\AccountCleanupLog.txt"
)

# Initialize logging
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
"=== Account Cleanup Started: $timestamp ===" | Tee-Object -FilePath $LogPath -Append
"Inactivity Threshold: $InactiveDays days" | Tee-Object -FilePath $LogPath -Append

function Test-Prerequisites {
    try {
        Import-Module ActiveDirectory -ErrorAction Stop
        Write-Host "✓ Active Directory module loaded" -ForegroundColor Green
        Add-Content -Path $LogPath -Value "✓ AD module loaded"
    }
    catch {
        Write-Host "✗ Failed to load AD module. Admin privileges required." -ForegroundColor Red
        Add-Content -Path $LogPath -Value "✗ AD module load failed: $_"
        exit 1
    }
    
    # Verify archive OU exists
    try {
        Get-ADOrganizationalUnit -Identity $ArchiveOU -ErrorAction Stop | Out-Null
        Write-Host "✓ Archive OU verified: $ArchiveOU" -ForegroundColor Green
        Add-Content -Path $LogPath -Value "✓ Archive OU verified"
    }
    catch {
        Write-Host "✗ Archive OU not found: $ArchiveOU" -ForegroundColor Red
        Add-Content -Path $LogPath -Value "✗ Archive OU not found: $_"
        exit 1
    }
}

function Get-InactiveAccounts {
    param(
        [int]$DaysThreshold
    )
    
    try {
        $cutoffDate = (Get-Date).AddDays(-$DaysThreshold)
        
        # Query for enabled accounts without recent logon
        $inactiveAccounts = Search-ADAccount -AccountInactive -TimeSpan $([TimeSpan]::FromDays($DaysThreshold)) `
                                             -UsersOnly | Where-Object {$_.Enabled -eq $true}
        
        Write-Host "✓ Found $($inactiveAccounts.Count) inactive accounts" -ForegroundColor Green
        Add-Content -Path $LogPath -Value "✓ Found $($inactiveAccounts.Count) inactive accounts"
        
        return $inactiveAccounts
    }
    catch {
        Write-Host "✗ Failed to query inactive accounts: $_" -ForegroundColor Red
        Add-Content -Path $LogPath -Value "✗ Query failed: $_"
        return $null
    }
}

function Disable-InactiveAccount {
    param(
        [object]$Account,
        [string]$ArchiveOU
    )
    
    $samAccountName = $Account.SamAccountName
    $displayName = $Account.Name
    
    try {
        # Disable the account
        Disable-ADAccount -Identity $samAccountName -ErrorAction Stop
        
        # Move to archive OU
        Move-ADObject -Identity $Account.ObjectGUID `
                     -TargetPath $ArchiveOU `
                     -ErrorAction Stop
        
        # Add description
        $disableDate = Get-Date -Format "yyyy-MM-dd"
        Set-ADUser -Identity $samAccountName `
                  -Description "Disabled: $disableDate (Inactivity)" `
                  -ErrorAction Stop
        
        Write-Host "✓ Disabled and archived: $displayName" -ForegroundColor Yellow
        Add-Content -Path $LogPath -Value "✓ Disabled/Archived: $displayName ($samAccountName) on $disableDate"
        
        return $true
    }
    catch {
        Write-Host "✗ Failed to process account $displayName : $_" -ForegroundColor Red
        Add-Content -Path $LogPath -Value "✗ Failed: $displayName - $_"
        return $false
    }
}

function Create-BackupReport {
    param(
        [object[]]$Accounts
    )
    
    try {
        $reportPath = "$env:USERPROFILE\Desktop\InactiveAccounts_Backup.csv"
        
        $Accounts | Select-Object Name, SamAccountName, LastLogonDate, @{
            Name = "DaysInactive"
            Expression = {[math]::Round(((Get-Date) - $_.LastLogonDate).Days)}
        } | Export-Csv -Path $reportPath -NoTypeInformation -Force
        
        Write-Host "✓ Backup report created: $reportPath" -ForegroundColor Green
        Add-Content -Path $LogPath -Value "✓ Backup report: $reportPath"
    }
    catch {
        Write-Host "✗ Failed to create backup report: $_" -ForegroundColor Red
        Add-Content -Path $LogPath -Value "✗ Backup report failed: $_"
    }
}

# Main execution
Test-Prerequisites

$inactiveAccounts = Get-InactiveAccounts -DaysThreshold $InactiveDays

if ($inactiveAccounts) {
    # Create backup before making changes
    Create-BackupReport -Accounts $inactiveAccounts
    
    $processedCount = 0
    $failedCount = 0
    
    # Confirm before proceeding
    Write-Host "`n⚠ WARNING: About to disable $($inactiveAccounts.Count) inactive accounts" -ForegroundColor Red
    Write-Host "⚠ Backup report has been created" -ForegroundColor Red
    $confirm = Read-Host "Continue? (yes/no)"
    
    if ($confirm -ne "yes") {
        Write-Host "Operation cancelled by user" -ForegroundColor Yellow
        Add-Content -Path $LogPath -Value "Operation cancelled by user"
        exit 0
    }
    
    foreach ($account in $inactiveAccounts) {
        $disabled = Disable-InactiveAccount -Account $account -ArchiveOU $ArchiveOU
        
        if ($disabled) {
            $processedCount++
        }
        else {
            $failedCount++
        }
    }
    
    $summary = "=== Cleanup Complete === Processed: $processedCount | Failed: $failedCount"
    Write-Host $summary -ForegroundColor Cyan
    Add-Content -Path $LogPath -Value $summary
}
else {
    Write-Host "No inactive accounts found or query failed." -ForegroundColor Green
    Add-Content -Path $LogPath -Value "No inactive accounts found"
}

Write-Host "`n✓ Log file: $LogPath" -ForegroundColor Green
