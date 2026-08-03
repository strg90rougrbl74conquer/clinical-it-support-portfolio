<#
.SYNOPSIS
Automatically escalate stalled ServiceNow tickets that exceed SLA thresholds.

.DESCRIPTION
Queries ServiceNow for incidents nearing or exceeding SLA time. Updates priority,
adds notes, and notifies managers via REST API integration.

.PARAMETER ServiceNowInstance
ServiceNow instance URL (e.g., https://company.service-now.com)

.PARAMETER APIUser
ServiceNow API user credentials

.PARAMETER SLAMinutes
SLA threshold in minutes. Default: 240 (4 hours)

.EXAMPLE
.\Escalate-StalledTickets.ps1 -ServiceNowInstance "https://company.service-now.com"

.NOTES
Requires: ServiceNow API access with authentication
Author: IT Operations
Version: 1.0
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$ServiceNowInstance,
    
    [Parameter(Mandatory=$false)]
    [int]$SLAMinutes = 240,
    
    [Parameter(Mandatory=$false)]
    [string]$LogPath = "$env:USERPROFILE\Desktop\SLAEscalationLog.txt"
)

# Initialize logging
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
"=== SLA Escalation Started: $timestamp ===" | Tee-Object -FilePath $LogPath -Append

# ServiceNow API configuration
$apiUser = Read-Host "Enter ServiceNow API username"
$apiPass = Read-Host "Enter ServiceNow API password" -AsSecureString
$credential = New-Object System.Management.Automation.PSCredential($apiUser, $apiPass)

function Get-StalledIncidents {
    param(
        [string]$Instance,
        [int]$SLAThreshold,
        [PSCredential]$Credential
    )
    
    try {
        # Query incidents within SLA threshold
        $queryParams = @{
            "sysparm_query" = "active=true^ORstate=2^ORstate=1^ORDERBY-DESCpriority"
            "sysparm_limit" = 100
        }
        
        $uri = "$Instance/api/now/table/incident?" + 
               ($queryParams.Keys | ForEach-Object { "$_=$([uri]::EscapeDataString($queryParams[$_]))" }) -join "&"
        
        $response = Invoke-RestMethod -Uri $uri `
                                     -Method Get `
                                     -Credential $Credential `
                                     -ContentType "application/json"
        
        Write-Host "✓ Retrieved $(($response.result).Count) incidents from ServiceNow" -ForegroundColor Green
        Add-Content -Path $LogPath -Value "✓ Retrieved $(($response.result).Count) incidents"
        
        return $response.result
    }
    catch {
        Write-Host "✗ Failed to query ServiceNow: $_" -ForegroundColor Red
        Add-Content -Path $LogPath -Value "✗ Query failed: $_"
        return $null
    }
}

function Update-IncidentPriority {
    param(
        [string]$IncidentId,
        [string]$NewPriority,
        [string]$EscalationNote,
        [string]$Instance,
        [PSCredential]$Credential
    )
    
    try {
        $body = @{
            priority = $NewPriority
            work_notes = $EscalationNote
            assignment_group = "ServiceDesk Management"
        } | ConvertTo-Json
        
        $uri = "$Instance/api/now/table/incident/$IncidentId"
        
        Invoke-RestMethod -Uri $uri `
                         -Method Patch `
                         -Credential $Credential `
                         -ContentType "application/json" `
                         -Body $body | Out-Null
        
        return $true
    }
    catch {
        Write-Host "✗ Failed to update incident $IncidentId : $_" -ForegroundColor Red
        Add-Content -Path $LogPath -Value "✗ Update failed for $IncidentId : $_"
        return $false
    }
}

function Test-SLAThreshold {
    param(
        [datetime]$CreatedTime,
        [int]$SLAMinutes
    )
    
    $elapsed = (Get-Date) - $CreatedTime
    return $elapsed.TotalMinutes -gt $SLAMinutes
}

# Main execution
$incidents = Get-StalledIncidents -Instance $ServiceNowInstance `
                                  -SLAThreshold $SLAMinutes `
                                  -Credential $credential

if ($incidents) {
    $escalatedCount = 0
    
    foreach ($incident in $incidents) {
        $created = [datetime]$incident.sys_created_on
        
        if (Test-SLAThreshold -CreatedTime $created -SLAMinutes $SLAMinutes) {
            $elapsedHours = [math]::Round(((Get-Date) - $created).TotalHours, 2)
            $escalationNote = "AUTOMATED ESCALATION: Ticket exceeded $SLAMinutes minute SLA. Elapsed: $elapsedHours hours. Escalated for immediate attention."
            
            $updated = Update-IncidentPriority -IncidentId $incident.sys_id `
                                               -NewPriority "1" `
                                               -EscalationNote $escalationNote `
                                               -Instance $ServiceNowInstance `
                                               -Credential $credential
            
            if ($updated) {
                $escalatedCount++
                Write-Host "✓ Escalated: $($incident.number) - $($incident.short_description)" -ForegroundColor Yellow
                Add-Content -Path $LogPath -Value "✓ Escalated: $($incident.number) - Elapsed: $elapsedHours hours"
            }
        }
    }
    
    $summary = "=== Escalation Complete === Total Escalated: $escalatedCount"
    Write-Host $summary -ForegroundColor Cyan
    Add-Content -Path $LogPath -Value $summary
}
else {
    Write-Host "No incidents found or query failed." -ForegroundColor Yellow
    Add-Content -Path $LogPath -Value "No incidents found or query failed"
}
