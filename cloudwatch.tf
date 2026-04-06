# ─── Log Groups ───────────────────────────────────────────────────────────────

resource "aws_cloudwatch_log_group" "crw" {
  name              = "/crm-lab/crw"
  retention_in_days = 30
  tags              = merge(local.tags_crw, { Name = "/crm-lab/crw" })
}

resource "aws_cloudwatch_log_group" "cra" {
  name              = "/crm-lab/cra"
  retention_in_days = 30
  tags              = merge(local.tags_cra, { Name = "/crm-lab/cra" })
}

resource "aws_cloudwatch_log_group" "sql" {
  name              = "/crm-lab/sql"
  retention_in_days = 30
  tags              = merge(local.tags_sql, { Name = "/crm-lab/sql" })
}

# ─── SNS Topic for alarms ─────────────────────────────────────────────────────

resource "aws_sns_topic" "alarms" {
  name = "${local.name_prefix}-alarms"
  tags = merge(local.common_tags, { Name = "${local.name_prefix}-alarms" })
}

resource "aws_sns_topic_subscription" "alarms_email" {
  count     = var.alarm_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

# ─── CPU alarms ───────────────────────────────────────────────────────────────

resource "aws_cloudwatch_metric_alarm" "crw_cpu" {
  alarm_name          = "${local.name_prefix}-crw-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 5
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "CRW ASG CPU > 80% for 5 minutes"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.crw.name
  }

  tags = merge(local.tags_crw, { Name = "${local.name_prefix}-crw-cpu-high" })
}

resource "aws_cloudwatch_metric_alarm" "cra_cpu" {
  alarm_name          = "${local.name_prefix}-cra-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 5
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "CRA ASG CPU > 80% for 5 minutes"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.cra.name
  }

  tags = merge(local.tags_cra, { Name = "${local.name_prefix}-cra-cpu-high" })
}

resource "aws_cloudwatch_metric_alarm" "sql_cpu" {
  alarm_name          = "${local.name_prefix}-sql-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 5
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "SQL EC2 CPU > 80% for 5 minutes"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]

  dimensions = {
    InstanceId = aws_instance.sql.id
  }

  tags = merge(local.tags_sql, { Name = "${local.name_prefix}-sql-cpu-high" })
}

# ─── ALB unhealthy host alarms ────────────────────────────────────────────────

resource "aws_cloudwatch_metric_alarm" "alb_web_unhealthy" {
  alarm_name          = "${local.name_prefix}-alb-web-unhealthy-hosts"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Maximum"
  threshold           = 0
  alarm_description   = "ALB-Web has unhealthy CRW targets"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]

  dimensions = {
    LoadBalancer = aws_lb.web.arn_suffix
    TargetGroup  = aws_lb_target_group.crw.arn_suffix
  }

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-alb-web-unhealthy-hosts" })
}

resource "aws_cloudwatch_metric_alarm" "alb_app_unhealthy_12443" {
  alarm_name          = "${local.name_prefix}-alb-app-unhealthy-hosts-12443"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Maximum"
  threshold           = 0
  alarm_description   = "ALB-App has unhealthy CRA targets on :12443"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]

  dimensions = {
    LoadBalancer = aws_lb.app.arn_suffix
    TargetGroup  = aws_lb_target_group.cra_12443.arn_suffix
  }

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-alb-app-unhealthy-hosts-12443" })
}

# ─── CloudWatch Dashboard ─────────────────────────────────────────────────────

resource "aws_cloudwatch_dashboard" "crm" {
  dashboard_name = "${local.name_prefix}-overview"

  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric", width = 8, height = 6,
        properties = {
          title  = "CRW CPU Utilization"
          metrics = [["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", aws_autoscaling_group.crw.name]]
          period = 60, stat = "Average", view = "timeSeries"
        }
      },
      {
        type = "metric", width = 8, height = 6,
        properties = {
          title  = "CRA CPU Utilization"
          metrics = [["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", aws_autoscaling_group.cra.name]]
          period = 60, stat = "Average", view = "timeSeries"
        }
      },
      {
        type = "metric", width = 8, height = 6,
        properties = {
          title  = "SQL CPU Utilization"
          metrics = [["AWS/EC2", "CPUUtilization", "InstanceId", aws_instance.sql.id]]
          period = 60, stat = "Average", view = "timeSeries"
        }
      },
      {
        type = "metric", width = 12, height = 6,
        properties = {
          title  = "ALB-Web Request Count"
          metrics = [["AWS/ApplicationELB", "RequestCount", "LoadBalancer", aws_lb.web.arn_suffix]]
          period = 60, stat = "Sum", view = "timeSeries"
        }
      },
      {
        type = "metric", width = 12, height = 6,
        properties = {
          title  = "ALB Unhealthy Hosts"
          metrics = [
            ["AWS/ApplicationELB", "UnHealthyHostCount", "LoadBalancer", aws_lb.web.arn_suffix, "TargetGroup", aws_lb_target_group.crw.arn_suffix],
            ["AWS/ApplicationELB", "UnHealthyHostCount", "LoadBalancer", aws_lb.app.arn_suffix, "TargetGroup", aws_lb_target_group.cra_12443.arn_suffix],
          ]
          period = 60, stat = "Maximum", view = "timeSeries"
        }
      },
    ]
  })
}
