# ─── CodeDeploy Application ───────────────────────────────────────────────────

resource "aws_codedeploy_app" "crm" {
  name             = var.codedeploy_app_name
  compute_platform = "Server"
}

# ─── Deployment group: CRW ────────────────────────────────────────────────────

resource "aws_codedeploy_deployment_group" "crw" {
  app_name               = aws_codedeploy_app.crm.name
  deployment_group_name  = "${local.name_prefix}-dg-crw"
  service_role_arn       = aws_iam_role.codedeploy.arn
  deployment_config_name = "CodeDeployDefault.OneAtATime"

  autoscaling_groups = [aws_autoscaling_group.crw.name]

  deployment_style {
    deployment_option = "WITHOUT_TRAFFIC_CONTROL"
    deployment_type   = "IN_PLACE"
  }

  auto_rollback_configuration {
    enabled = true
    events  = ["DEPLOYMENT_FAILURE"]
  }

  tags = merge(local.tags_crw, { Name = "${local.name_prefix}-dg-crw" })
}

# ─── Deployment group: CRA ────────────────────────────────────────────────────

resource "aws_codedeploy_deployment_group" "cra" {
  app_name               = aws_codedeploy_app.crm.name
  deployment_group_name  = "${local.name_prefix}-dg-cra"
  service_role_arn       = aws_iam_role.codedeploy.arn
  deployment_config_name = "CodeDeployDefault.OneAtATime"

  autoscaling_groups = [aws_autoscaling_group.cra.name]

  deployment_style {
    deployment_option = "WITHOUT_TRAFFIC_CONTROL"
    deployment_type   = "IN_PLACE"
  }

  auto_rollback_configuration {
    enabled = true
    events  = ["DEPLOYMENT_FAILURE"]
  }

  tags = merge(local.tags_cra, { Name = "${local.name_prefix}-dg-cra" })
}

# ─── Deployment group: SQL ────────────────────────────────────────────────────

resource "aws_codedeploy_deployment_group" "sql" {
  app_name               = aws_codedeploy_app.crm.name
  deployment_group_name  = "${local.name_prefix}-dg-sql"
  service_role_arn       = aws_iam_role.codedeploy.arn
  deployment_config_name = "CodeDeployDefault.OneAtATime"

  ec2_tag_set {
    ec2_tag_filter {
      key   = "Role"
      type  = "KEY_AND_VALUE"
      value = "SQL"
    }
    ec2_tag_filter {
      key   = "Environment"
      type  = "KEY_AND_VALUE"
      value = var.environment
    }
  }

  deployment_style {
    deployment_option = "WITHOUT_TRAFFIC_CONTROL"
    deployment_type   = "IN_PLACE"
  }

  auto_rollback_configuration {
    enabled = true
    events  = ["DEPLOYMENT_FAILURE"]
  }

  tags = merge(local.tags_sql, { Name = "${local.name_prefix}-dg-sql" })
}
