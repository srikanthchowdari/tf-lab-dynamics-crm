# ─── Backup vault ─────────────────────────────────────────────────────────────

resource "aws_backup_vault" "sql" {
  name = "${local.name_prefix}-sql-backup-vault"
  tags = merge(local.tags_sql, { Name = "${local.name_prefix}-sql-backup-vault" })
}

# ─── Backup plan ──────────────────────────────────────────────────────────────

resource "aws_backup_plan" "sql" {
  name = "${local.name_prefix}-sql-backup-plan"

  rule {
    rule_name         = "daily-02-aest"
    target_vault_name = aws_backup_vault.sql.name
    # 02:00 AEST = 16:00 UTC (AEST is UTC+10)
    schedule          = "cron(0 16 * * ? *)"
    start_window      = 60
    completion_window = 120

    lifecycle {
      delete_after = 7
    }
  }

  tags = merge(local.tags_sql, { Name = "${local.name_prefix}-sql-backup-plan" })
}

# ─── IAM role for AWS Backup ──────────────────────────────────────────────────

data "aws_iam_policy_document" "backup_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "backup" {
  name               = "${local.name_prefix}-role-backup"
  assume_role_policy = data.aws_iam_policy_document.backup_assume_role.json
  tags               = merge(local.common_tags, { Name = "${local.name_prefix}-role-backup" })
}

resource "aws_iam_role_policy_attachment" "backup_managed" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_iam_role_policy_attachment" "backup_restore" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
}

# ─── Backup selection: SQL EC2 EBS volumes by tag ─────────────────────────────

resource "aws_backup_selection" "sql" {
  name         = "${local.name_prefix}-sql-backup-selection"
  plan_id      = aws_backup_plan.sql.id
  iam_role_arn = aws_iam_role.backup.arn

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "Role"
    value = "SQL"
  }
}
