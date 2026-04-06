#Requires -Version 5.1
<#
.SYNOPSIS
  CodeDeploy lifecycle hook: ApplicationStart
  Starts CRM services after the new revision has been installed.
#>

$ErrorActionPreference = 'Stop'
$logFile = 'C:\CRMDeploy\application-start.log'
New-Item -ItemType Directory -Force -Path (Split-Path $logFile) | Out-Null

function Write-Log {
  param([string]$Message)
  $entry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $Message"
  Add-Content -Path $logFile -Value $entry
  Write-Host $entry
}

function Wait-ForService {
  param([string]$ServiceName, [int]$TimeoutSeconds = 120)
  $elapsed = 0
  while ($elapsed -lt $TimeoutSeconds) {
    $svc = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
    if ($svc -and $svc.Status -eq 'Running') {
      Write-Log "Service '$ServiceName' is Running."
      return $true
    }
    Start-Sleep -Seconds 5
    $elapsed += 5
  }
  Write-Log "ERROR: Service '$ServiceName' did not reach Running state within $TimeoutSeconds seconds."
  return $false
}

$instanceId = (Invoke-RestMethod -Uri 'http://169.254.169.254/latest/meta-data/instance-id' -UseBasicParsing)
$role = (Get-EC2Tag -Filter @{Name='resource-id';Values=$instanceId},@{Name='key';Values='Role'}).Value
Write-Log "Role: $role  InstanceId: $instanceId"

switch ($role) {
  'CRW' {
    Write-Log "Starting IIS (W3SVC)..."
    Start-Service -Name W3SVC
    if (-not (Wait-ForService 'W3SVC')) { exit 1 }
  }
  'CRA' {
    Write-Log "Starting CRM async service..."
    Start-Service -Name 'MSCRMAsyncService' -ErrorAction SilentlyContinue
    Write-Log "Starting CRM deployment service..."
    Start-Service -Name 'MSCRMDeploymentService' -ErrorAction SilentlyContinue
    if (-not (Wait-ForService 'MSCRMAsyncService')) { exit 1 }
    if (-not (Wait-ForService 'MSCRMDeploymentService')) { exit 1 }
  }
  'SQL' {
    Write-Log "SQL role — verifying SQL Server service is running..."
    if (-not (Wait-ForService 'MSSQLSERVER')) { exit 1 }
  }
}

Write-Log "ApplicationStart complete."
exit 0
