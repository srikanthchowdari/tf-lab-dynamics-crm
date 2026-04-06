# ─── General ──────────────────────────────────────────────────────────────────

variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "ap-southeast-2"
}

variable "aws_account_id" {
  description = "AWS account ID (dev account)."
  type        = string
  default     = "358311272498"
}

variable "environment" {
  description = "Environment label applied to all resource names and tags."
  type        = string
  default     = "lab"
}

variable "project" {
  description = "Project label applied to all resource names and tags."
  type        = string
  default     = "dynamics-crm"
}

# ─── Networking ───────────────────────────────────────────────────────────────

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.10.0.0/16"
}

variable "availability_zone" {
  description = "Single AZ for all subnets (lab cost saving)."
  type        = string
  default     = "ap-southeast-2a"
}

variable "subnet_cidr_dmz" {
  description = "CIDR for the DMZ subnet (ALB-facing, public)."
  type        = string
  default     = "10.10.0.0/24"
}

variable "subnet_cidr_frontend" {
  description = "CIDR for the Frontend subnet (CRW, private)."
  type        = string
  default     = "10.10.1.0/24"
}

variable "subnet_cidr_app" {
  description = "CIDR for the App subnet (CRA, private)."
  type        = string
  default     = "10.10.2.0/24"
}

variable "subnet_cidr_db" {
  description = "CIDR for the DB subnet (SQL, private)."
  type        = string
  default     = "10.10.3.0/24"
}

variable "mgmt_cidr" {
  description = "Trusted CIDR allowed RDP (:3389) access via the management security group."
  type        = string
  default     = "10.0.0.0/8"
}

# ─── Instance types ───────────────────────────────────────────────────────────

variable "instance_type_crw" {
  description = "EC2 instance type for CRW (web front-end)."
  type        = string
  default     = "t3.medium"
}

variable "instance_type_cra" {
  description = "EC2 instance type for CRA (app back-end)."
  type        = string
  default     = "t3.medium"
}

variable "instance_type_sql" {
  description = "EC2 instance type for SQL Server."
  type        = string
  default     = "t3.large"
}

# ─── ASG sizing ───────────────────────────────────────────────────────────────

variable "asg_crw_min" {
  description = "CRW ASG minimum capacity."
  type        = number
  default     = 1
}

variable "asg_crw_max" {
  description = "CRW ASG maximum capacity."
  type        = number
  default     = 2
}

variable "asg_cra_min" {
  description = "CRA ASG minimum capacity."
  type        = number
  default     = 1
}

variable "asg_cra_max" {
  description = "CRA ASG maximum capacity."
  type        = number
  default     = 2
}

# ─── AMI SSM parameter paths (written by tf-lab-image-builder) ────────────────

variable "ssm_param_ami_crw" {
  description = "SSM Parameter Store path for the CRW golden AMI ID."
  type        = string
  default     = "/crm-lab/ami/crw"
}

variable "ssm_param_ami_cra" {
  description = "SSM Parameter Store path for the CRA golden AMI ID."
  type        = string
  default     = "/crm-lab/ami/cra"
}

variable "ssm_param_ami_sql" {
  description = "SSM Parameter Store path for the SQL golden AMI ID."
  type        = string
  default     = "/crm-lab/ami/sql"
}

# ─── Secrets Manager secret names ─────────────────────────────────────────────

variable "secret_name_domain_join" {
  description = "Secrets Manager secret name for domain join credentials."
  type        = string
  default     = "crm-lab/domain-join-credentials"
}

variable "secret_name_ssl_cert" {
  description = "Secrets Manager secret name for the SSL certificate PFX."
  type        = string
  default     = "crm-lab/ssl-cert-pfx"
}

variable "secret_name_crm_service_account" {
  description = "Secrets Manager secret name for the Dynamics CRM service account password."
  type        = string
  default     = "crm-lab/crm-service-account"
}

variable "secret_name_sql_sa" {
  description = "Secrets Manager secret name for the SQL Server SA password."
  type        = string
  default     = "crm-lab/sql-sa-password"
}

variable "secret_name_adfs" {
  description = "Secrets Manager secret name for ADFS configuration."
  type        = string
  default     = "crm-lab/adfs-config"
}

variable "secret_name_jfrog" {
  description = "Secrets Manager secret name for JFrog Artifactory credentials."
  type        = string
  default     = "crm-lab/jfrog-artifactory"
}

# ─── SSM parameter paths for non-sensitive config ─────────────────────────────

variable "ssm_param_domain_name" {
  description = "SSM parameter path for the Active Directory domain name."
  type        = string
  default     = "/crm-lab/domain/name"
}

variable "ssm_param_dc_ip_primary" {
  description = "SSM parameter path for the primary DC IP."
  type        = string
  default     = "/crm-lab/domain/dc-ip-primary"
}

variable "ssm_param_dc_ip_secondary" {
  description = "SSM parameter path for the secondary DC IP."
  type        = string
  default     = "/crm-lab/domain/dc-ip-secondary"
}

variable "ssm_param_ou_path" {
  description = "SSM parameter path for the OU path for computer objects."
  type        = string
  default     = "/crm-lab/domain/ou-path"
}

variable "ssm_param_cert_thumbprint" {
  description = "SSM parameter path for the SSL certificate thumbprint."
  type        = string
  default     = "/crm-lab/ssl/cert-thumbprint"
}

# ─── ACM certificate ──────────────────────────────────────────────────────────

variable "acm_certificate_arn" {
  description = "ARN of the ACM certificate used for ALB HTTPS listeners."
  type        = string
  default     = ""
}

# ─── Route 53 ─────────────────────────────────────────────────────────────────

variable "private_hosted_zone_name" {
  description = "Name of the Route 53 private hosted zone."
  type        = string
  default     = "crm-lab.internal"
}

# ─── CodeDeploy ───────────────────────────────────────────────────────────────

variable "codedeploy_app_name" {
  description = "Name of the CodeDeploy application."
  type        = string
  default     = "dynamics-crm-lab"
}

# ─── CloudWatch / alerting ────────────────────────────────────────────────────

variable "alarm_email" {
  description = "Email address for CloudWatch alarm SNS notifications."
  type        = string
  default     = ""
}

# ─── Scheduler (EventBridge) — UTC cron expressions ──────────────────────────

variable "scheduler_stop_cron" {
  description = "UTC cron for stopping all lab EC2s/ASGs (19:00 AEST = 09:00 UTC)."
  type        = string
  default     = "cron(0 9 ? * MON-FRI *)"
}

variable "scheduler_start_cron" {
  description = "UTC cron for starting all lab EC2s/ASGs (07:00 AEST = 21:00 UTC previous day)."
  type        = string
  default     = "cron(0 21 ? * SUN-THU *)"
}
