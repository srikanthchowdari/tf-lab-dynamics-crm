# EC2 Image Builder pipelines are managed by the tf-lab-image-builder repo.
# That repo builds golden AMIs monthly and writes the resulting AMI IDs to:
#
#   /crm-lab/ami/crw
#   /crm-lab/ami/cra
#   /crm-lab/ami/sql
#
# This repo reads those SSM parameters in data.tf (data.aws_ssm_parameter.ami_*)
# and resolves the final AMI IDs in locals.tf (local.ami_crw / ami_cra / ami_sql)
# with an automatic fallback to the latest Windows Server 2022 AMI.
#
# No Image Builder resources are created here.
