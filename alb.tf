# ─── ALB-Web (internet-facing, :443) ──────────────────────────────────────────

resource "aws_lb" "web" {
  name               = "${local.name_prefix}-alb-web"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_web.id]
  subnets            = [aws_subnet.dmz.id]

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-alb-web" })
}

resource "aws_lb_target_group" "crw" {
  name     = "${local.name_prefix}-tg-crw"
  port     = 443
  protocol = "HTTPS"
  vpc_id   = aws_vpc.main.id

  health_check {
    protocol            = "HTTPS"
    path                = "/"
    port                = "traffic-port"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    interval            = 30
    timeout             = 10
    matcher             = "200-399"
  }

  tags = merge(local.tags_crw, { Name = "${local.name_prefix}-tg-crw" })
}

resource "aws_lb_listener" "web_https" {
  load_balancer_arn = aws_lb.web.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.acm_certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.crw.arn
  }
}

resource "aws_lb_listener" "web_http_redirect" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

# ─── ALB-App (internal, :12443 and :6443) ─────────────────────────────────────

resource "aws_lb" "app" {
  name               = "${local.name_prefix}-alb-app"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_app.id]
  subnets            = [aws_subnet.dmz.id]

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-alb-app" })
}

resource "aws_lb_target_group" "cra_12443" {
  name     = "${local.name_prefix}-tg-cra-12443"
  port     = 12443
  protocol = "HTTPS"
  vpc_id   = aws_vpc.main.id

  health_check {
    protocol            = "HTTPS"
    path                = "/"
    port                = "traffic-port"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    interval            = 30
    timeout             = 10
    matcher             = "200-399"
  }

  tags = merge(local.tags_cra, { Name = "${local.name_prefix}-tg-cra-12443" })
}

resource "aws_lb_target_group" "cra_6443" {
  name     = "${local.name_prefix}-tg-cra-6443"
  port     = 6443
  protocol = "HTTPS"
  vpc_id   = aws_vpc.main.id

  health_check {
    protocol            = "HTTPS"
    path                = "/"
    port                = "traffic-port"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    interval            = 30
    timeout             = 10
    matcher             = "200-399"
  }

  tags = merge(local.tags_cra, { Name = "${local.name_prefix}-tg-cra-6443" })
}

resource "aws_lb_listener" "app_12443" {
  load_balancer_arn = aws_lb.app.arn
  port              = 12443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.acm_certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.cra_12443.arn
  }
}

resource "aws_lb_listener" "app_6443" {
  load_balancer_arn = aws_lb.app.arn
  port              = 6443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.acm_certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.cra_6443.arn
  }
}
