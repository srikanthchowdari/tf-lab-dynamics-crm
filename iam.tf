# ─── Shared assume-role policy for EC2 ───────────────────────────────────────

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# ─── Shared inline policy: CloudWatch agent + SSM Session Manager ─────────────

data "aws_iam_policy_document" "ec2_base" {
  statement {
    sid    = "CloudWatchAgent"
    effect = "Allow"
    actions = [
      "cloudwatch:PutMetricData",
      "ec2:DescribeVolumes",
      "ec2:DescribeTags",
      "logs:PutLogEvents",
      "logs:DescribeLogStreams",
      "logs:DescribeLogGroups",
      "logs:CreateLogStream",
      "logs:CreateLogGroup",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "SSMSessionManager"
    effect = "Allow"
    actions = [
      "ssm:UpdateInstanceInformation",
      "ssmmessages:CreateControlChannel",
      "ssmmessages:CreateDataChannel",
      "ssmmessages:OpenControlChannel",
      "ssmmessages:OpenDataChannel",
      "ec2messages:AcknowledgeMessage",
      "ec2messages:DeleteMessage",
      "ec2messages:FailMessage",
      "ec2messages:GetEndpoint",
      "ec2messages:GetMessages",
      "ec2messages:SendReply",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "ReadSSMParameters"
    effect = "Allow"
    actions = [
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParametersByPath",
    ]
    resources = ["arn:aws:ssm:${var.aws_region}:${var.aws_account_id}:parameter/crm-lab/*"]
  }

  statement {
    sid    = "ReadSecretsManager"
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
    ]
    resources = ["arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:crm-lab/*"]
  }
}

# ─── CRW IAM role ─────────────────────────────────────────────────────────────

resource "aws_iam_role" "crw" {
  name               = "${local.name_prefix}-role-crw"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
  tags               = merge(local.tags_crw, { Name = "${local.name_prefix}-role-crw" })
}

resource "aws_iam_role_policy" "crw_base" {
  name   = "base"
  role   = aws_iam_role.crw.id
  policy = data.aws_iam_policy_document.ec2_base.json
}

resource "aws_iam_instance_profile" "crw" {
  name = "${local.name_prefix}-profile-crw"
  role = aws_iam_role.crw.name
  tags = merge(local.tags_crw, { Name = "${local.name_prefix}-profile-crw" })
}

# ─── CRA IAM role ─────────────────────────────────────────────────────────────

resource "aws_iam_role" "cra" {
  name               = "${local.name_prefix}-role-cra"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
  tags               = merge(local.tags_cra, { Name = "${local.name_prefix}-role-cra" })
}

resource "aws_iam_role_policy" "cra_base" {
  name   = "base"
  role   = aws_iam_role.cra.id
  policy = data.aws_iam_policy_document.ec2_base.json
}

resource "aws_iam_instance_profile" "cra" {
  name = "${local.name_prefix}-profile-cra"
  role = aws_iam_role.cra.name
  tags = merge(local.tags_cra, { Name = "${local.name_prefix}-profile-cra" })
}

# ─── SQL IAM role (base + S3 backup write) ────────────────────────────────────

data "aws_iam_policy_document" "sql_extra" {
  statement {
    sid    = "S3BackupWrite"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:ListBucket",
    ]
    resources = [
      "arn:aws:s3:::${local.name_prefix}-sql-backups",
      "arn:aws:s3:::${local.name_prefix}-sql-backups/*",
    ]
  }
}

resource "aws_iam_role" "sql" {
  name               = "${local.name_prefix}-role-sql"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
  tags               = merge(local.tags_sql, { Name = "${local.name_prefix}-role-sql" })
}

resource "aws_iam_role_policy" "sql_base" {
  name   = "base"
  role   = aws_iam_role.sql.id
  policy = data.aws_iam_policy_document.ec2_base.json
}

resource "aws_iam_role_policy" "sql_backup" {
  name   = "s3-backup"
  role   = aws_iam_role.sql.id
  policy = data.aws_iam_policy_document.sql_extra.json
}

resource "aws_iam_instance_profile" "sql" {
  name = "${local.name_prefix}-profile-sql"
  role = aws_iam_role.sql.name
  tags = merge(local.tags_sql, { Name = "${local.name_prefix}-profile-sql" })
}

# ─── CodeDeploy service role ──────────────────────────────────────────────────

data "aws_iam_policy_document" "codedeploy_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["codedeploy.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "codedeploy" {
  name               = "${local.name_prefix}-role-codedeploy"
  assume_role_policy = data.aws_iam_policy_document.codedeploy_assume_role.json
  tags               = merge(local.common_tags, { Name = "${local.name_prefix}-role-codedeploy" })
}

resource "aws_iam_role_policy_attachment" "codedeploy_managed" {
  role       = aws_iam_role.codedeploy.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSCodeDeployRole"
}

# Allow CodeDeploy to read JFrog credentials from Secrets Manager
data "aws_iam_policy_document" "codedeploy_secrets" {
  statement {
    sid    = "ReadJFrogSecret"
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
    ]
    resources = ["arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:crm-lab/jfrog-artifactory*"]
  }
}

resource "aws_iam_role_policy" "codedeploy_secrets" {
  name   = "read-jfrog-secret"
  role   = aws_iam_role.codedeploy.id
  policy = data.aws_iam_policy_document.codedeploy_secrets.json
}

# ─── GitHub Actions OIDC role ─────────────────────────────────────────────────

data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

data "aws_iam_policy_document" "github_actions_assume_role" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:srich816/tf-lab-dynamics-crm:*"]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name               = "${local.name_prefix}-role-github-actions"
  assume_role_policy = data.aws_iam_policy_document.github_actions_assume_role.json
  tags               = merge(local.common_tags, { Name = "${local.name_prefix}-role-github-actions" })
}

resource "aws_iam_role_policy_attachment" "github_actions_admin" {
  role       = aws_iam_role.github_actions.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
