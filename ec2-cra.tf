# ─── User data: domain join + SSL cert bind on first boot ─────────────────────

locals {
  cra_userdata = <<-POWERSHELL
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

    # Bind SSL cert to CRM services on :12443 and :6443
    # (Dynamics CRM async service and deployment service bind certs via netsh — done by Ansible)

    Restart-Computer -Force
    </powershell>
  POWERSHELL
}

# ─── Launch Template ──────────────────────────────────────────────────────────

resource "aws_launch_template" "cra" {
  name_prefix   = "${local.name_prefix}-lt-cra-"
  image_id      = local.ami_cra
  instance_type = var.instance_type_cra
  user_data     = base64encode(local.cra_userdata)

  iam_instance_profile {
    arn = aws_iam_instance_profile.cra.arn
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.cra.id, aws_security_group.mgmt.id]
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
    tags          = merge(local.tags_cra, { Name = "${local.name_prefix}-cra" })
  }

  tag_specifications {
    resource_type = "volume"
    tags          = merge(local.tags_cra, { Name = "${local.name_prefix}-cra-os" })
  }

  tags = merge(local.tags_cra, { Name = "${local.name_prefix}-lt-cra" })

  lifecycle {
    create_before_destroy = true
  }
}

# ─── Auto Scaling Group ───────────────────────────────────────────────────────

resource "aws_autoscaling_group" "cra" {
  name                = "${local.name_prefix}-asg-cra"
  min_size            = var.asg_cra_min
  max_size            = var.asg_cra_max
  desired_capacity    = var.asg_cra_min
  vpc_zone_identifier = [aws_subnet.app.id]

  target_group_arns = [
    aws_lb_target_group.cra_12443.arn,
    aws_lb_target_group.cra_6443.arn,
  ]

  launch_template {
    id      = aws_launch_template.cra.id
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
    value               = "${local.name_prefix}-cra"
    propagate_at_launch = true
  }

  dynamic "tag" {
    for_each = local.tags_cra
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }
}
