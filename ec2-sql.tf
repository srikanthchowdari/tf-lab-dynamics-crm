# ─── User data: domain join on first boot ─────────────────────────────────────

locals {
  sql_userdata = <<-POWERSHELL
    <powershell>
    # Retrieve domain join credentials from Secrets Manager
    $secret = Get-SECSecretValue -SecretId "${var.secret_name_domain_join}" | Select-Object -ExpandProperty SecretString | ConvertFrom-Json
    $domain   = (Get-SSMParameter -Name "${var.ssm_param_domain_name}").Value
    $ouPath   = (Get-SSMParameter -Name "${var.ssm_param_ou_path}").Value
    $password = ConvertTo-SecureString $secret.password -AsPlainText -Force
    $cred     = New-Object System.Management.Automation.PSCredential("$domain\$($secret.username)", $password)

    Add-Computer -DomainName $domain -OUPath $ouPath -Credential $cred -Restart -Force
    </powershell>
  POWERSHELL
}

# ─── SQL EC2 instance ─────────────────────────────────────────────────────────

resource "aws_instance" "sql" {
  ami                    = local.ami_sql
  instance_type          = var.instance_type_sql
  subnet_id              = aws_subnet.db.id
  iam_instance_profile   = aws_iam_instance_profile.sql.name
  vpc_security_group_ids = [aws_security_group.sql.id, aws_security_group.mgmt.id]
  user_data              = local.sql_userdata

  # OS disk
  root_block_device {
    volume_type           = "gp3"
    volume_size           = 100
    delete_on_termination = true
    tags                  = merge(local.tags_sql, { Name = "${local.name_prefix}-sql-os" })
  }

  tags = merge(local.tags_sql, { Name = "${local.name_prefix}-sql" })
}

# ─── Data disk (D: drive — SQL data files) ────────────────────────────────────

resource "aws_ebs_volume" "sql_data" {
  availability_zone = var.availability_zone
  type              = "gp3"
  size              = 200
  encrypted         = true

  tags = merge(local.tags_sql, { Name = "${local.name_prefix}-sql-data" })
}

resource "aws_volume_attachment" "sql_data" {
  device_name  = "/dev/sdb"
  volume_id    = aws_ebs_volume.sql_data.id
  instance_id  = aws_instance.sql.id
  force_detach = false
}

# ─── Log disk (E: drive — SQL log files) ──────────────────────────────────────

resource "aws_ebs_volume" "sql_log" {
  availability_zone = var.availability_zone
  type              = "gp3"
  size              = 100
  encrypted         = true

  tags = merge(local.tags_sql, { Name = "${local.name_prefix}-sql-log" })
}

resource "aws_volume_attachment" "sql_log" {
  device_name  = "/dev/sdc"
  volume_id    = aws_ebs_volume.sql_log.id
  instance_id  = aws_instance.sql.id
  force_detach = false
}
