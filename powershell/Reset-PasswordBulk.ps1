<#
.SYNOPSIS
Bulk reset passwords for Active Directory user accounts from CSV input.

.DESCRIPTION
Reads a list of usernames from CSV, generates secure temporary passwords, resets
accounts, and forces password change at next logon. Exports credentials to secure file.

.PARAMETER CSVPath
Path to CSV file containing usernames (header: "Username")

.PARAMETER OutputPath
Path to save temporary credentials. Defaults to desktop.

.PARAMETER PasswordLength
Length of temporary password. Default: 12 characters

.EXAMPLE
.\Reset-PasswordBulk.ps1 -CSVPath "C:\Users.csv"

.NOTES
Requires: Active Directory module, admin privileges
Author: IT Operations
Version: 1.0
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$CSVPath,
    
    [Parameter(Mandatory=$false)]
    [string]$OutputPath = "$env:USERPROFILE\Desktop\TemporaryPasswords.csv",
    
    [Parameter(Mandatory=$false)]
    [int]$PasswordLength = 12
)

# Initialize logging
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$logPath = "$env:USERPROFILE\Desktop\PasswordResetLog.txt"
"=== Bulk Password Reset Started: $timestamp ===" | Tee-Object -FilePath $logPath -Append

function Test-Prerequisites {
    try {
        Import-Module ActiveDirectory -ErrorAction Stop
        Write-Host "✓ Active Directory module loaded" -ForegroundColor Green
        Add-Content -Path $logPath -Value "✓ AD module loaded"
    }
    catch {
        Write-Host "✗ Failed to load AD module. Admin privileges required." -ForegroundColor Red
        Add-Content -Path $logPath -Value "✗ AD module load failed: $_"
        exit 1
    }
    
    if (-not (Test-Path $CSVPath)) {
        Write-Host "✗ CSV file not found: $CSVPath" -ForegroundColor Red
        exit 1
    }
}

function New-SecurePassword {
    param([int]$Length = 12)
    
    $charSet = @{
        Uppercase = [char[]]'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
        Lowercase = [char[]]'abcdefghijklmnopqrstuvwxyz'
        Numbers = [char[]]'0123456789'
        Symbols = [char[]]'!@#$%^&*'
    }
    
    $password = @()
    $password += $charSet.Uppercase | Get-Random
    $password += $charSet.Lowercase | Get-Random
    $password += $charSet.Numbers | Get-Random
    $password += $charSet.Symbols | Get-Random
    
    $allChars = $charSet.Uppercase + $charSet.Lowercase + $charSet.Numbers + $charSet.Symbols
    for ($i = 4; $i -lt $Length; $i++) {
        $password += $allChars | Get-Random
    }
    
    return ($password | Sort-Object {Get-Random}) -join ''
}

function Reset-UserPassword {
    param(
        [string]$Username,
        [string]$Password
    )
    
    try {
        $securePassword = ConvertTo-SecureString $Password -AsPlainText -Force
        Set-ADAccountPassword -Identity $Username `
                             -NewPassword $securePassword `
                             -Reset -ErrorAction Stop
        
        Set-ADUser -Identity $Username -ChangePasswordAtLogon $true -ErrorAction Stop
        
        Write-Host "✓ Password reset: $Username" -ForegroundColor Green
        Add-Content -Path $logPath -Value "✓ Reset: $Username"
        
        return $true
    }
    catch {
        Write-Host "✗ Failed to reset password for $Username : $_" -ForegroundColor Red
        Add-Content -Path $logPath -Value "✗ Failed: $Username - $_"
        return $false
    }
}

# Main execution
Test-Prerequisites

$users = Import-Csv $CSVPath
$results = @()
$successCount = 0
$failureCount = 0

Write-Host "Processing $($users.Count) users..." -ForegroundColor Cyan
Add-Content -Path $logPath -Value "Processing $($users.Count) users"

foreach ($user in $users) {
    $username = $user.Username
    $tempPassword = New-SecurePassword -Length $PasswordLength
    
    $resetSuccess = Reset-UserPassword -Username $username -Password $tempPassword
    
    if ($resetSuccess) {
        $successCount++
        $results += [PSCustomObject]@{
            Username = $username
            TemporaryPassword = $tempPassword
            ResetTime = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            Status = "Success"
        }
    }
    else {
        $failureCount++
        $results += [PSCustomObject]@{
            Username = $username
            TemporaryPassword = "FAILED"
            ResetTime = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            Status = "Failed"
        }
    }
}

# Export credentials to CSV
$results | Export-Csv -Path $OutputPath -NoTypeInformation -Force

$summary = "=== Password Reset Complete === Successful: $successCount | Failed: $failureCount | Exported: $OutputPath"
Write-Host $summary -ForegroundColor Cyan
Add-Content -Path $logPath -Value $summary

# Security reminder
Write-Host "`n⚠ SECURITY REMINDER: Temporary passwords exported to $OutputPath" -ForegroundColor Yellow
Write-Host "⚠ Share credentials securely (email/password manager, NOT unencrypted)" -ForegroundColor Yellow
Add-Content -Path $logPath -Value "SECURITY: Credentials exported - ensure secure distribution"
