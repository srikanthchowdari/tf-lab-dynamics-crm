#Requires -Version 5.1
<#
.SYNOPSIS
  CodeDeploy lifecycle hook: AfterInstall
  Sets file permissions and applies environment-specific config after files are copied.
#>

$ErrorActionPreference = 'Stop'
$logFile = 'C:\CRMDeploy\after-install.log'
New-Item -ItemType Directory -Force -Path (Split-Path $logFile) | Out-Null

function Write-Log {
  param([string]$Message)
  $entry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $Message"
  Add-Content -Path $logFile -Value $entry
  Write-Host $entry
}

$instanceId = (Invoke-RestMethod -Uri 'http://169.254.169.254/latest/meta-data/instance-id' -UseBasicParsing)
$role = (Get-EC2Tag -Filter @{Name='resource-id';Values=$instanceId},@{Name='key';Values='Role'}).Value
Write-Log "Role: $role  InstanceId: $instanceId"

# Retrieve service account from Secrets Manager for permission grants
Import-Module AWSPowerShell.NetCore -ErrorAction SilentlyContinue
$svcSecret = Get-SECSecretValue -SecretId 'crm-lab/crm-service-account' | Select-Object -ExpandProperty SecretString | ConvertFrom-Json
$svcAccount = $svcSecret.username

switch ($role) {
  'CRW' {
    $deployPath = 'C:\inetpub\wwwroot'
    Write-Log "Setting NTFS permissions on $deployPath for $svcAccount..."
    $acl = Get-Acl $deployPath
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule($svcAccount, 'Modify', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
    $acl.SetAccessRule($rule)
    Set-Acl $deployPath $acl
    Write-Log "Permissions set."
  }
  'CRA' {
    $deployPath = 'C:\Program Files\Microsoft Dynamics CRM'
    if (Test-Path $deployPath) {
      Write-Log "Setting NTFS permissions on $deployPath for $svcAccount..."
      $acl = Get-Acl $deployPath
      $rule = New-Object System.Security.AccessControl.FileSystemAccessRule($svcAccount, 'Modify', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
      $acl.SetAccessRule($rule)
      Set-Acl $deployPath $acl
    }
  }
  'SQL' {
    Write-Log "SQL role — no file permission changes required."
  }
}

# Log deployed revision info to Windows Event Log
$revision = $env:DEPLOYMENT_ID
Write-EventLog -LogName Application -Source 'CodeDeploy' -EventId 1000 -EntryType Information `
  -Message "CodeDeploy AfterInstall: Role=$role DeploymentId=$revision" -ErrorAction SilentlyContinue

Write-Log "AfterInstall complete."
exit 0
