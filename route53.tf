# ─── Private hosted zone ──────────────────────────────────────────────────────

resource "aws_route53_zone" "private" {
  name = var.private_hosted_zone_name

  vpc {
    vpc_id = aws_vpc.main.id
  }

  tags = merge(local.common_tags, { Name = var.private_hosted_zone_name })
}

# ─── DNS records ──────────────────────────────────────────────────────────────

resource "aws_route53_record" "crm_web" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "crm.${var.private_hosted_zone_name}"
  type    = "A"

  alias {
    name                   = aws_lb.web.dns_name
    zone_id                = aws_lb.web.zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "crm_app" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "crm-app.${var.private_hosted_zone_name}"
  type    = "A"

  alias {
    name                   = aws_lb.app.dns_name
    zone_id                = aws_lb.app.zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "sql" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "sql.${var.private_hosted_zone_name}"
  type    = "A"
  ttl     = 300
  records = [aws_instance.sql.private_ip]
}
