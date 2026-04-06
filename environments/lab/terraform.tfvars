aws_region     = "ap-southeast-2"
aws_account_id = "358311272498"
environment    = "lab"
project        = "dynamics-crm"

# ─── Networking ───────────────────────────────────────────────────────────────
availability_zone    = "ap-southeast-2a"
vpc_cidr             = "10.10.0.0/16"
subnet_cidr_dmz      = "10.10.0.0/24"
subnet_cidr_frontend = "10.10.1.0/24"
subnet_cidr_app      = "10.10.2.0/24"
subnet_cidr_db       = "10.10.3.0/24"
mgmt_cidr            = "10.0.0.0/8"

# ─── Instance types ───────────────────────────────────────────────────────────
instance_type_crw = "t3.medium"
instance_type_cra = "t3.medium"
instance_type_sql = "t3.large"

# ─── ASG sizing ───────────────────────────────────────────────────────────────
asg_crw_min = 1
asg_crw_max = 2
asg_cra_min = 1
asg_cra_max = 2

# ─── AMI SSM parameter paths ──────────────────────────────────────────────────
ssm_param_ami_crw = "/crm-lab/ami/crw"
ssm_param_ami_cra = "/crm-lab/ami/cra"
ssm_param_ami_sql = "/crm-lab/ami/sql"

# ─── Secrets Manager secret names ─────────────────────────────────────────────
secret_name_domain_join         = "crm-lab/domain-join-credentials"
secret_name_ssl_cert            = "crm-lab/ssl-cert-pfx"
secret_name_crm_service_account = "crm-lab/crm-service-account"
secret_name_sql_sa              = "crm-lab/sql-sa-password"
secret_name_adfs                = "crm-lab/adfs-config"
secret_name_jfrog               = "crm-lab/jfrog-artifactory"

# ─── SSM parameter paths ──────────────────────────────────────────────────────
ssm_param_domain_name      = "/crm-lab/domain/name"
ssm_param_dc_ip_primary    = "/crm-lab/domain/dc-ip-primary"
ssm_param_dc_ip_secondary  = "/crm-lab/domain/dc-ip-secondary"
ssm_param_ou_path          = "/crm-lab/domain/ou-path"
ssm_param_cert_thumbprint  = "/crm-lab/ssl/cert-thumbprint"

# ─── ACM certificate ──────────────────────────────────────────────────────────
# Populate with real ACM certificate ARN after first apply
acm_certificate_arn = ""

# ─── Route 53 ─────────────────────────────────────────────────────────────────
private_hosted_zone_name = "crm-lab.internal"

# ─── CodeDeploy ───────────────────────────────────────────────────────────────
codedeploy_app_name = "dynamics-crm-lab"

# ─── Alerting ─────────────────────────────────────────────────────────────────
# Populate with your email address to receive CloudWatch alarm notifications
alarm_email = ""

# ─── Scheduler (UTC) ──────────────────────────────────────────────────────────
# Stop:  19:00 AEST = 09:00 UTC, Mon–Fri
# Start: 07:00 AEST = 21:00 UTC previous day, Sun–Thu
scheduler_stop_cron  = "cron(0 9 ? * MON-FRI *)"
scheduler_start_cron = "cron(0 21 ? * SUN-THU *)"
