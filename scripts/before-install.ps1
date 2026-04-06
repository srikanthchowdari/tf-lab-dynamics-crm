#Requires -Version 5.1
<#
.SYNOPSIS
  CodeDeploy lifecycle hook: BeforeInstall
  Stops CRM services and backs up config before the new revision is installed.
#>

$ErrorActionPreference = 'Stop'
$logFile = 'C:\CRMDeploy\before-install.log'
New-Item -ItemType Directory -Force -Path (Split-Path $logFile) | Out-Null

function Write-Log {
  param([string]$Message)
  $entry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $Message"
  Add-Content -Path $logFile -Value $entry
  Write-Host $entry
}

# Determine role from EC2 tag
$instanceId = (Invoke-RestMethod -Uri 'http://169.254.169.254/latest/meta-data/instance-id' -UseBasicParsing)
$role = (Get-EC2Tag -Filter @{Name='resource-id';Values=$instanceId},@{Name='key';Values='Role'}).Value
Write-Log "Role: $role  InstanceId: $instanceId"

# Check available disk space (require at least 2 GB free on C:)
$freeGB = [math]::Round((Get-PSDrive C).Free / 1GB, 2)
Write-Log "Free disk space on C: $freeGB GB"
if ($freeGB -lt 2) {
  Write-Log "ERROR: Less than 2 GB free on C: — aborting deployment."
  exit 1
}

# Back up current config files
$backupDir = "C:\CRMDeploy\Backups\$(Get-Date -Format 'yyyyMMdd-HHmmss')"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

switch ($role) {
  'CRW' {
    Write-Log "Stopping IIS..."
    Stop-Service -Name W3SVC -Force
    $webConfig = 'C:\inetpub\wwwroot\web.config'
    if (Test-Path $webConfig) {
      Copy-Item $webConfig "$backupDir\web.config" -Force
      Write-Log "Backed up web.config to $backupDir"
    }
  }
  'CRA' {
    Write-Log "Stopping CRM async and deployment services..."
    Stop-Service -Name 'MSCRMAsyncService' -Force -ErrorAction SilentlyContinue
    Stop-Service -Name 'MSCRMDeploymentService' -Force -ErrorAction SilentlyContinue
  }
  'SQL' {
    Write-Log "SQL role — no services stopped pre-install."
  }
  default {
    Write-Log "Unknown role '$role' — no services stopped."
  }
}

Write-Log "BeforeInstall complete."
exit 0
