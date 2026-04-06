# ─── User data: domain join + SSL cert bind on first boot ─────────────────────

locals {
  crw_userdata = <<-POWERSHELL
    <powershell>
    # Retrieve secrets from Secrets Manager and config from SSM
    $djSecret  = Get-SECSecretValue -SecretId "${var.secret_name_domain_join}" | Select-Object -ExpandProperty SecretString | ConvertFrom-Json
    $sslSecret = Get-SECSecretValue -SecretId "${var.secret_name_ssl_cert}"    | Select-Object -ExpandProperty SecretString | ConvertFrom-Json
    $domain    = (Get-SSMParameter -Name "${var.ssm_param_domain_name}").Value
    $ouPath    = (Get-SSMParameter -Name "${var.ssm_param_ou_path}").Value
    $thumbprint = (Get-SSMParameter -Name "${var.ssm_param_cert_thumbprint}").Value

    # Domain join
    $password = ConvertTo-SecureString $djSecret.password -AsPlainText -Force
    $cred     = New-Object System.Management.Automation.PSCredential("$domain\$($djSecret.username)", $password)
    Add-Computer -DomainName $domain -OUPath $ouPath -Credential $cred -Force

    # Import SSL certificate
    $certBytes = [Convert]::FromBase64String($sslSecret.pfx_base64)
    $certPass  = ConvertTo-SecureString $sslSecret.passphrase -AsPlainText -Force
    Import-PfxCertificate -FilePath ([IO.Path]::GetTempFileName()) -CertStoreLocation Cert:\LocalMachine\My -Password $certPass

    # Bind SSL cert to IIS HTTPS site on port 443
    Import-Module WebAdministration
    New-WebBinding -Name "Default Web Site" -Protocol https -Port 443 -SslFlags 0
    $binding = Get-WebBinding -Name "Default Web Site" -Protocol https
    $binding.AddSslCertificate($thumbprint, "My")

    Restart-Computer -Force
    </powershell>
  POWERSHELL
}

# ─── Launch Template ──────────────────────────────────────────────────────────

resource "aws_launch_template" "crw" {
  name_prefix            = "${local.name_prefix}-lt-crw-"
  image_id               = local.ami_crw
  instance_type          = var.instance_type_crw
  user_data              = base64encode(local.crw_userdata)

  iam_instance_profile {
    arn = aws_iam_instance_profile.crw.arn
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.crw.id, aws_security_group.mgmt.id]
  }

  block_device_mappings {
    device_name = "/dev/sda1"
    ebs {
      volume_type           = "gp3"
      volume_size           = 100
      delete_on_termination = true
      encrypted             = true
    }
  }

  tag_specifications {
    resource_type = "instance"
    tags          = merge(local.tags_crw, { Name = "${local.name_prefix}-crw" })
  }

  tag_specifications {
    resource_type = "volume"
    tags          = merge(local.tags_crw, { Name = "${local.name_prefix}-crw-os" })
  }

  tags = merge(local.tags_crw, { Name = "${local.name_prefix}-lt-crw" })

  lifecycle {
    create_before_destroy = true
  }
}

# ─── Auto Scaling Group ───────────────────────────────────────────────────────

resource "aws_autoscaling_group" "crw" {
  name                = "${local.name_prefix}-asg-crw"
  min_size            = var.asg_crw_min
  max_size            = var.asg_crw_max
  desired_capacity    = var.asg_crw_min
  vpc_zone_identifier = [aws_subnet.frontend.id]

  target_group_arns = [aws_lb_target_group.crw.arn]

  launch_template {
    id      = aws_launch_template.crw.id
    version = "$Latest"
  }

  health_check_type         = "ELB"
  health_check_grace_period = 600

  # Warm Pool disabled for lab cost saving
  # warm_pool { ... }

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50
    }
  }

  tag {
    key                 = "Name"
    value               = "${local.name_prefix}-crw"
    propagate_at_launch = true
  }

  dynamic "tag" {
    for_each = local.tags_crw
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }
}
