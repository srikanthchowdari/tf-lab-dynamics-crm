#Requires -Version 5.1
<#
.SYNOPSIS
  CodeDeploy lifecycle hook: ValidateService
  Health checks the deployment. Exit 0 = success, Exit 1 = trigger auto rollback.
#>

$ErrorActionPreference = 'Stop'
$logFile = 'C:\CRMDeploy\validate-service.log'
New-Item -ItemType Directory -Force -Path (Split-Path $logFile) | Out-Null

function Write-Log {
  param([string]$Message)
  $entry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $Message"
  Add-Content -Path $logFile -Value $entry
  Write-Host $entry
}

function Test-TcpPort {
  param([string]$Host, [int]$Port, [int]$TimeoutMs = 3000)
  try {
    $tcp = New-Object System.Net.Sockets.TcpClient
    $result = $tcp.BeginConnect($Host, $Port, $null, $null)
    $success = $result.AsyncWaitHandle.WaitOne($TimeoutMs)
    $tcp.Close()
    return $success
  } catch {
    return $false
  }
}

$instanceId = (Invoke-RestMethod -Uri 'http://169.254.169.254/latest/meta-data/instance-id' -UseBasicParsing)
$role = (Get-EC2Tag -Filter @{Name='resource-id';Values=$instanceId},@{Name='key';Values='Role'}).Value
Write-Log "Role: $role  InstanceId: $instanceId"

$failed = $false

switch ($role) {
  'CRW' {
    # HTTP health check on localhost
    try {
      $response = Invoke-WebRequest -Uri 'https://localhost/' -UseBasicParsing -SkipCertificateCheck -TimeoutSec 10
      if ($response.StatusCode -ge 200 -and $response.StatusCode -lt 400) {
        Write-Log "CRW health check passed: HTTP $($response.StatusCode)"
      } else {
        Write-Log "ERROR: CRW health check returned HTTP $($response.StatusCode)"
        $failed = $true
      }
    } catch {
      Write-Log "ERROR: CRW health check failed — $_"
      $failed = $true
    }
    # Verify IIS is running
    $svc = Get-Service -Name W3SVC -ErrorAction SilentlyContinue
    if ($svc.Status -ne 'Running') {
      Write-Log "ERROR: W3SVC is not Running (status: $($svc.Status))"
      $failed = $true
    }
  }
  'CRA' {
    foreach ($port in @(12443, 6443)) {
      if (Test-TcpPort -Host 'localhost' -Port $port) {
        Write-Log "CRA TCP check passed on :$port"
      } else {
        Write-Log "ERROR: CRA TCP check failed on :$port"
        $failed = $true
      }
    }
    foreach ($svcName in @('MSCRMAsyncService', 'MSCRMDeploymentService')) {
      $svc = Get-Service -Name $svcName -ErrorAction SilentlyContinue
      if ($svc.Status -ne 'Running') {
        Write-Log "ERROR: $svcName is not Running (status: $($svc.Status))"
        $failed = $true
      }
    }
  }
  'SQL' {
    # TCP check on SQL default port
    if (Test-TcpPort -Host 'localhost' -Port 1433) {
      Write-Log "SQL TCP check passed on :1433"
    } else {
      Write-Log "ERROR: SQL TCP check failed on :1433"
      $failed = $true
    }
    $svc = Get-Service -Name 'MSSQLSERVER' -ErrorAction SilentlyContinue
    if ($svc.Status -ne 'Running') {
      Write-Log "ERROR: MSSQLSERVER is not Running (status: $($svc.Status))"
      $failed = $true
    }
  }
}

if ($failed) {
  Write-Log "ValidateService FAILED — CodeDeploy will trigger auto rollback."
  exit 1
}

Write-Log "ValidateService PASSED."
exit 0
