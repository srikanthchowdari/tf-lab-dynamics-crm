# Non-sensitive configuration parameters.
# Created as placeholders with dummy values — update manually after first apply,
# or populate from tf-lab-core-platform outputs via CLI/console.
#
# AMI ID parameters (/crm-lab/ami/*) are NOT created here —
# they are written by tf-lab-image-builder and only read by data.tf.

resource "aws_ssm_parameter" "domain_name" {
  name        = var.ssm_param_domain_name
  description = "Active Directory domain name for the CRM lab."
  type        = "String"
  value       = "PLACEHOLDER"
  tags        = merge(local.common_tags, { Name = var.ssm_param_domain_name })

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "dc_ip_primary" {
  name        = var.ssm_param_dc_ip_primary
  description = "Primary domain controller IP (managed by tf-lab-core-platform)."
  type        = "String"
  value       = "PLACEHOLDER"
  tags        = merge(local.common_tags, { Name = var.ssm_param_dc_ip_primary })

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "dc_ip_secondary" {
  name        = var.ssm_param_dc_ip_secondary
  description = "Secondary domain controller IP (managed by tf-lab-core-platform)."
  type        = "String"
  value       = "PLACEHOLDER"
  tags        = merge(local.common_tags, { Name = var.ssm_param_dc_ip_secondary })

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "ou_path" {
  name        = var.ssm_param_ou_path
  description = "OU path for CRM lab computer objects in Active Directory."
  type        = "String"
  value       = "PLACEHOLDER"
  tags        = merge(local.common_tags, { Name = var.ssm_param_ou_path })

  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "cert_thumbprint" {
  name        = var.ssm_param_cert_thumbprint
  description = "Thumbprint of the SSL certificate bound to IIS/CRM services."
  type        = "String"
  value       = "PLACEHOLDER"
  tags        = merge(local.common_tags, { Name = var.ssm_param_cert_thumbprint })

  lifecycle {
    ignore_changes = [value]
  }
}
