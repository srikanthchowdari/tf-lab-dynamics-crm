# ─── Fallback AMI: latest Windows Server 2022 Full ───────────────────────────
# Used when the golden AMI SSM parameters do not yet exist.

data "aws_ami" "windows_2022" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["Windows_Server-2022-English-Full-Base-*"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# ─── Golden AMI IDs from SSM Parameter Store ─────────────────────────────────
# Written by tf-lab-image-builder after each monthly build.
# count = 1 by default; set to 0 via tfvars to force fallback to Windows 2022 AMI.

data "aws_ssm_parameter" "ami_crw" {
  count = 1
  name  = var.ssm_param_ami_crw
}

data "aws_ssm_parameter" "ami_cra" {
  count = 1
  name  = var.ssm_param_ami_cra
}

data "aws_ssm_parameter" "ami_sql" {
  count = 1
  name  = var.ssm_param_ami_sql
}

# ─── Non-sensitive config from SSM ───────────────────────────────────────────

data "aws_ssm_parameter" "domain_name" {
  name = var.ssm_param_domain_name
}

data "aws_ssm_parameter" "dc_ip_primary" {
  name = var.ssm_param_dc_ip_primary
}

data "aws_ssm_parameter" "dc_ip_secondary" {
  name = var.ssm_param_dc_ip_secondary
}

data "aws_ssm_parameter" "ou_path" {
  name = var.ssm_param_ou_path
}

data "aws_ssm_parameter" "cert_thumbprint" {
  name = var.ssm_param_cert_thumbprint
}

# ─── Current AWS account / region (for ARN construction) ─────────────────────

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
