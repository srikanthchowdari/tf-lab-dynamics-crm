# ─── IAM role for EventBridge Scheduler ──────────────────────────────────────

data "aws_iam_policy_document" "scheduler_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["scheduler.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "scheduler_policy" {
  statement {
    sid    = "ASGScheduling"
    effect = "Allow"
    actions = [
      "autoscaling:UpdateAutoScalingGroup",
      "autoscaling:DescribeAutoScalingGroups",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "EC2Scheduling"
    effect = "Allow"
    actions = [
      "ec2:StartInstances",
      "ec2:StopInstances",
      "ec2:DescribeInstances",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role" "scheduler" {
  name               = "${local.name_prefix}-role-scheduler"
  assume_role_policy = data.aws_iam_policy_document.scheduler_assume_role.json
  tags               = merge(local.common_tags, { Name = "${local.name_prefix}-role-scheduler" })
}

resource "aws_iam_role_policy" "scheduler" {
  name   = "ec2-asg-control"
  role   = aws_iam_role.scheduler.id
  policy = data.aws_iam_policy_document.scheduler_policy.json
}

# ─── Stop schedules (09:00 UTC = 19:00 AEST, Mon–Fri) ────────────────────────

resource "aws_scheduler_schedule" "crw_stop" {
  name       = "${local.name_prefix}-crw-stop"
  group_name = "default"

  flexible_time_window { mode = "OFF" }
  schedule_expression = var.scheduler_stop_cron

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:autoscaling:updateAutoScalingGroup"
    role_arn = aws_iam_role.scheduler.arn
    input = jsonencode({
      AutoScalingGroupName = aws_autoscaling_group.crw.name
      MinSize              = 0
      MaxSize              = var.asg_crw_max
      DesiredCapacity      = 0
    })
  }
}

resource "aws_scheduler_schedule" "cra_stop" {
  name       = "${local.name_prefix}-cra-stop"
  group_name = "default"

  flexible_time_window { mode = "OFF" }
  schedule_expression = var.scheduler_stop_cron

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:autoscaling:updateAutoScalingGroup"
    role_arn = aws_iam_role.scheduler.arn
    input = jsonencode({
      AutoScalingGroupName = aws_autoscaling_group.cra.name
      MinSize              = 0
      MaxSize              = var.asg_cra_max
      DesiredCapacity      = 0
    })
  }
}

resource "aws_scheduler_schedule" "sql_stop" {
  name       = "${local.name_prefix}-sql-stop"
  group_name = "default"

  flexible_time_window { mode = "OFF" }
  schedule_expression = var.scheduler_stop_cron

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:ec2:stopInstances"
    role_arn = aws_iam_role.scheduler.arn
    input    = jsonencode({ InstanceIds = [aws_instance.sql.id] })
  }
}

# ─── Start schedules (21:00 UTC = 07:00 AEST next day, Sun–Thu) ──────────────

resource "aws_scheduler_schedule" "crw_start" {
  name       = "${local.name_prefix}-crw-start"
  group_name = "default"

  flexible_time_window { mode = "OFF" }
  schedule_expression = var.scheduler_start_cron

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:autoscaling:updateAutoScalingGroup"
    role_arn = aws_iam_role.scheduler.arn
    input = jsonencode({
      AutoScalingGroupName = aws_autoscaling_group.crw.name
      MinSize              = var.asg_crw_min
      MaxSize              = var.asg_crw_max
      DesiredCapacity      = var.asg_crw_min
    })
  }
}

resource "aws_scheduler_schedule" "cra_start" {
  name       = "${local.name_prefix}-cra-start"
  group_name = "default"

  flexible_time_window { mode = "OFF" }
  schedule_expression = var.scheduler_start_cron

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:autoscaling:updateAutoScalingGroup"
    role_arn = aws_iam_role.scheduler.arn
    input = jsonencode({
      AutoScalingGroupName = aws_autoscaling_group.cra.name
      MinSize              = var.asg_cra_min
      MaxSize              = var.asg_cra_max
      DesiredCapacity      = var.asg_cra_min
    })
  }
}

resource "aws_scheduler_schedule" "sql_start" {
  name       = "${local.name_prefix}-sql-start"
  group_name = "default"

  flexible_time_window { mode = "OFF" }
  schedule_expression = var.scheduler_start_cron

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:ec2:startInstances"
    role_arn = aws_iam_role.scheduler.arn
    input    = jsonencode({ InstanceIds = [aws_instance.sql.id] })
  }
}
