locals {
  # Consistent name prefix for all resources: e.g. "crm-lab"
  name_prefix = "${var.project}-${var.environment}"

  # Common tags applied to every resource
  common_tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
    Repo        = "tf-lab-dynamics-crm"
  }

  # Per-role tags (merged with common_tags at point of use)
  tags_crw = merge(local.common_tags, { Role = "CRW" })
  tags_cra = merge(local.common_tags, { Role = "CRA" })
  tags_sql = merge(local.common_tags, { Role = "SQL" })

  # AMI selection: prefer golden AMI from SSM, fall back to latest Windows Server 2022
  # The try() returns null if the SSM parameter data source fails (parameter not yet created).
  ami_crw = try(data.aws_ssm_parameter.ami_crw[0].value, data.aws_ami.windows_2022.id)
  ami_cra = try(data.aws_ssm_parameter.ami_cra[0].value, data.aws_ami.windows_2022.id)
  ami_sql = try(data.aws_ssm_parameter.ami_sql[0].value, data.aws_ami.windows_2022.id)
}
