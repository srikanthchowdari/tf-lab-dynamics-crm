# ─── Networking ───────────────────────────────────────────────────────────────

output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.main.id
}

output "subnet_id_dmz" {
  description = "DMZ subnet ID."
  value       = aws_subnet.dmz.id
}

output "subnet_id_frontend" {
  description = "Frontend (CRW) subnet ID."
  value       = aws_subnet.frontend.id
}

output "subnet_id_app" {
  description = "App (CRA) subnet ID."
  value       = aws_subnet.app.id
}

output "subnet_id_db" {
  description = "DB (SQL) subnet ID."
  value       = aws_subnet.db.id
}

# ─── Load Balancers ───────────────────────────────────────────────────────────

output "alb_web_dns_name" {
  description = "ALB-Web public DNS name."
  value       = aws_lb.web.dns_name
}

output "alb_web_arn" {
  description = "ALB-Web ARN."
  value       = aws_lb.web.arn
}

output "alb_app_dns_name" {
  description = "ALB-App internal DNS name."
  value       = aws_lb.app.dns_name
}

output "alb_app_arn" {
  description = "ALB-App ARN."
  value       = aws_lb.app.arn
}

# ─── Compute ──────────────────────────────────────────────────────────────────

output "asg_crw_name" {
  description = "CRW Auto Scaling Group name."
  value       = aws_autoscaling_group.crw.name
}

output "asg_cra_name" {
  description = "CRA Auto Scaling Group name."
  value       = aws_autoscaling_group.cra.name
}

output "sql_instance_id" {
  description = "SQL EC2 instance ID."
  value       = aws_instance.sql.id
}

output "sql_private_ip" {
  description = "SQL EC2 private IP address."
  value       = aws_instance.sql.private_ip
}

# ─── CodeDeploy ───────────────────────────────────────────────────────────────

output "codedeploy_app_name" {
  description = "CodeDeploy application name."
  value       = aws_codedeploy_app.crm.name
}

# ─── CloudWatch ───────────────────────────────────────────────────────────────

output "log_group_crw" {
  description = "CloudWatch log group name for CRW."
  value       = aws_cloudwatch_log_group.crw.name
}

output "log_group_cra" {
  description = "CloudWatch log group name for CRA."
  value       = aws_cloudwatch_log_group.cra.name
}

output "log_group_sql" {
  description = "CloudWatch log group name for SQL."
  value       = aws_cloudwatch_log_group.sql.name
}

# ─── Secrets / SSM — ARNs for manual population reference ────────────────────

output "secret_arn_domain_join" {
  description = "ARN of the domain join credentials secret. Populate manually after apply."
  value       = aws_secretsmanager_secret.domain_join.arn
}

output "secret_arn_ssl_cert" {
  description = "ARN of the SSL cert PFX secret. Populate manually after apply."
  value       = aws_secretsmanager_secret.ssl_cert.arn
}

output "secret_arn_crm_service_account" {
  description = "ARN of the CRM service account secret. Populate manually after apply."
  value       = aws_secretsmanager_secret.crm_service_account.arn
}

output "secret_arn_sql_sa" {
  description = "ARN of the SQL SA password secret. Populate manually after apply."
  value       = aws_secretsmanager_secret.sql_sa.arn
}

output "secret_arn_jfrog" {
  description = "ARN of the JFrog Artifactory credentials secret. Populate manually after apply."
  value       = aws_secretsmanager_secret.jfrog.arn
}

output "ssm_param_domain_name" {
  description = "SSM parameter path for domain name. Populate manually after apply."
  value       = aws_ssm_parameter.domain_name.name
}

output "ssm_param_cert_thumbprint" {
  description = "SSM parameter path for SSL cert thumbprint. Populate manually after apply."
  value       = aws_ssm_parameter.cert_thumbprint.name
}

# ─── IAM ──────────────────────────────────────────────────────────────────────

output "github_actions_role_arn" {
  description = "ARN of the GitHub Actions OIDC role. Use as AWS_ROLE_ARN in GitHub secrets."
  value       = aws_iam_role.github_actions.arn
}
