<#
.SYNOPSIS
Monitor system health metrics and send email alerts when thresholds are exceeded.

.DESCRIPTION
Continuously monitors disk usage, CPU, memory, and network connectivity. Triggers
email alerts when metrics exceed configurable thresholds. Designed for healthcare IT ops.

.PARAMETER CPUThreshold
CPU usage percentage threshold for alert. Default: 80%

.PARAMETER MemoryThreshold
Memory usage percentage threshold for alert. Default: 85%

.PARAMETER DiskThreshold
Disk usage percentage threshold for alert. Default: 90%

.PARAMETER EmailAddress
Email address to receive alerts.

.EXAMPLE
.\Monitor-SystemHealth.ps1 -CPUThreshold 75 -EmailAddress "alerts@company.com"

.NOTES
Requires: Scheduled Task or continuous execution
Author: IT Operations
Version: 1.0
#>

param(
    [int]$CPUThreshold = 80,
    [int]$MemoryThreshold = 85,
    [int]$DiskThreshold = 90,
    [string]$EmailAddress = "itsupport@company.com"
)

$smtpServer = "smtp.company.com"
$smtpPort = 587

function Send-AlertEmail {
    param(
        [string]$Subject,
        [string]$Body
    )
    
    try {
        $cred = Get-Credential -Message "Enter SMTP credentials"
        $params = @{
            SmtpServer = $smtpServer
            Port = $smtpPort
            UseSsl = $true
            Credential = $cred
            From = "monitoring@company.com"
            To = $EmailAddress
            Subject = $Subject
            Body = $Body
        }
        Send-MailMessage @params
        Write-Host "✓ Alert sent: $Subject" -ForegroundColor Yellow
    }
    catch {
        Write-Host "✗ Failed to send email: $_" -ForegroundColor Red
    }
}

function Get-CPUUsage {
    $cpu = Get-WmiObject -Class Win32_Processor | Measure-Object -Property LoadPercentage -Average
    return [int]$cpu.Average
}

function Get-MemoryUsage {
    $totalMemory = (Get-WmiObject -Class Win32_ComputerSystem).TotalPhysicalMemory
    $freeMemory = (Get-WmiObject -Class Win32_OperatingSystem).FreePhysicalMemory * 1024
    $usedMemory = $totalMemory - $freeMemory
    return [math]::Round(($usedMemory / $totalMemory) * 100, 2)
}

function Get-DiskUsage {
    $drives = Get-Volume | Where-Object {$_.FileSystemLabel -ne ''}
    $diskAlerts = @()
    
    foreach ($drive in $drives) {
        $usedSpace = $drive.Size - $drive.SizeRemaining
        $percentUsed = [math]::Round(($usedSpace / $drive.Size) * 100, 2)
        
        if ($percentUsed -gt $DiskThreshold) {
            $diskAlerts += "Drive $($drive.DriveLetter): $percentUsed% full"
        }
    }
    
    return $diskAlerts
}

function Test-NetworkConnectivity {
    $testHosts = @("8.8.8.8", "1.1.1.1")
    $failedPings = 0
    
    foreach ($host in $testHosts) {
        if (-not (Test-Connection -ComputerName $host -Count 1 -Quiet)) {
            $failedPings++
        }
    }
    
    return ($failedPings -lt 2)
}

# Main monitoring loop
Write-Host "System Health Monitor Started - $(Get-Date)" -ForegroundColor Cyan
Write-Host "Thresholds: CPU=$CPUThreshold% | Memory=$MemoryThreshold% | Disk=$DiskThreshold%" -ForegroundColor Cyan

while ($true) {
    $timestamp = Get-Date -Format "HH:mm:ss"
    
    # Check CPU
    $cpu = Get-CPUUsage
    if ($cpu -gt $CPUThreshold) {
        $subject = "ALERT: High CPU Usage - $($env:COMPUTERNAME)"
        $body = "CPU Usage: $cpu% (Threshold: $CPUThreshold%)`nTime: $(Get-Date)"
        Send-AlertEmail -Subject $subject -Body $body
        Write-Host "[$timestamp] ⚠ CPU: $cpu% (ALERT)" -ForegroundColor Red
    }
    else {
        Write-Host "[$timestamp] ✓ CPU: $cpu%" -ForegroundColor Green
    }
    
    # Check Memory
    $memory = Get-MemoryUsage
    if ($memory -gt $MemoryThreshold) {
        $subject = "ALERT: High Memory Usage - $($env:COMPUTERNAME)"
        $body = "Memory Usage: $memory% (Threshold: $MemoryThreshold%)`nTime: $(Get-Date)"
        Send-AlertEmail -Subject $subject -Body $body
        Write-Host "[$timestamp] ⚠ Memory: $memory% (ALERT)" -ForegroundColor Red
    }
    else {
        Write-Host "[$timestamp] ✓ Memory: $memory%" -ForegroundColor Green
    }
    
    # Check Disk
    $diskAlerts = Get-DiskUsage
    if ($diskAlerts.Count -gt 0) {
        $subject = "ALERT: High Disk Usage - $($env:COMPUTERNAME)"
        $body = ($diskAlerts -join "`n") + "`nTime: $(Get-Date)"
        Send-AlertEmail -Subject $subject -Body $body
        Write-Host "[$timestamp] ⚠ Disk: $($diskAlerts -join ', ') (ALERT)" -ForegroundColor Red
    }
    else {
        Write-Host "[$timestamp] ✓ Disk: All drives normal" -ForegroundColor Green
    }
    
    # Check Network
    if (-not (Test-NetworkConnectivity)) {
        $subject = "ALERT: Network Connectivity Issue - $($env:COMPUTERNAME)"
        $body = "System has lost network connectivity.`nTime: $(Get-Date)"
        Send-AlertEmail -Subject $subject -Body $body
        Write-Host "[$timestamp] ⚠ Network: Connectivity issue (ALERT)" -ForegroundColor Red
    }
    else {
        Write-Host "[$timestamp] ✓ Network: Connected" -ForegroundColor Green
    }
    
    # Wait 5 minutes before next check
    Start-Sleep -Seconds 300
}
