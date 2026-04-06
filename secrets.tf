# All secrets are created as empty placeholders.
# Values must be populated manually in the AWS console or via CLI after first apply.

resource "aws_secretsmanager_secret" "domain_join" {
  name                    = var.secret_name_domain_join
  description             = "Domain join credentials for CRM lab EC2 instances."
  recovery_window_in_days = 0
  tags                    = merge(local.common_tags, { Name = var.secret_name_domain_join })
}

resource "aws_secretsmanager_secret" "ssl_cert" {
  name                    = var.secret_name_ssl_cert
  description             = "SSL certificate PFX (base64-encoded) and passphrase."
  recovery_window_in_days = 0
  tags                    = merge(local.common_tags, { Name = var.secret_name_ssl_cert })
}

resource "aws_secretsmanager_secret" "crm_service_account" {
  name                    = var.secret_name_crm_service_account
  description             = "Dynamics CRM service account username and password."
  recovery_window_in_days = 0
  tags                    = merge(local.common_tags, { Name = var.secret_name_crm_service_account })
}

resource "aws_secretsmanager_secret" "sql_sa" {
  name                    = var.secret_name_sql_sa
  description             = "SQL Server SA password."
  recovery_window_in_days = 0
  tags                    = merge(local.common_tags, { Name = var.secret_name_sql_sa })
}

resource "aws_secretsmanager_secret" "adfs" {
  name                    = var.secret_name_adfs
  description             = "ADFS application ID and federation metadata URL."
  recovery_window_in_days = 0
  tags                    = merge(local.common_tags, { Name = var.secret_name_adfs })
}

resource "aws_secretsmanager_secret" "jfrog" {
  name                    = var.secret_name_jfrog
  description             = "JFrog Artifactory URL, username, and API key for CodeDeploy artifact retrieval."
  recovery_window_in_days = 0
  tags                    = merge(local.common_tags, { Name = var.secret_name_jfrog })
}
