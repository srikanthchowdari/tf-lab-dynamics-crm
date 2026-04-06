# ─── ALB-Web security group ───────────────────────────────────────────────────

resource "aws_security_group" "alb_web" {
  name        = "${local.name_prefix}-sg-alb-web"
  description = "ALB-Web: allow HTTPS from internet"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP from internet (redirect to HTTPS)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-sg-alb-web" })
}

# ─── ALB-App security group ───────────────────────────────────────────────────

resource "aws_security_group" "alb_app" {
  name        = "${local.name_prefix}-sg-alb-app"
  description = "ALB-App: allow CRM ports from CRW subnet"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "CRM async service from CRW subnet"
    from_port   = 12443
    to_port     = 12443
    protocol    = "tcp"
    cidr_blocks = [var.subnet_cidr_frontend]
  }

  ingress {
    description = "CRM deployment service from CRW subnet"
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    cidr_blocks = [var.subnet_cidr_frontend]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-sg-alb-app" })
}

# ─── CRW security group ───────────────────────────────────────────────────────

resource "aws_security_group" "crw" {
  name        = "${local.name_prefix}-sg-crw"
  description = "CRW EC2: ingress from ALB-Web; egress to CRA via ALB-App"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "HTTPS from ALB-Web"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_web.id]
  }

  ingress {
    description     = "HTTP from ALB-Web (redirect)"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_web.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.tags_crw, { Name = "${local.name_prefix}-sg-crw" })
}

# ─── CRA security group ───────────────────────────────────────────────────────

resource "aws_security_group" "cra" {
  name        = "${local.name_prefix}-sg-cra"
  description = "CRA EC2: ingress from ALB-App; egress to SQL"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "CRM async service from ALB-App"
    from_port       = 12443
    to_port         = 12443
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_app.id]
  }

  ingress {
    description     = "CRM deployment service from ALB-App"
    from_port       = 6443
    to_port         = 6443
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_app.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.tags_cra, { Name = "${local.name_prefix}-sg-cra" })
}

# ─── SQL security group ───────────────────────────────────────────────────────

resource "aws_security_group" "sql" {
  name        = "${local.name_prefix}-sg-sql"
  description = "SQL EC2: SQL Server from CRA; SSRS from CRW and CRA"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SQL Server from CRA subnet"
    from_port   = 1433
    to_port     = 1433
    protocol    = "tcp"
    cidr_blocks = [var.subnet_cidr_app]
  }

  ingress {
    description = "SSRS from CRW subnet"
    from_port   = 1434
    to_port     = 1434
    protocol    = "tcp"
    cidr_blocks = [var.subnet_cidr_frontend]
  }

  ingress {
    description = "SSRS from CRA subnet"
    from_port   = 1434
    to_port     = 1434
    protocol    = "tcp"
    cidr_blocks = [var.subnet_cidr_app]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.tags_sql, { Name = "${local.name_prefix}-sg-sql" })
}

# ─── Management security group ────────────────────────────────────────────────

resource "aws_security_group" "mgmt" {
  name        = "${local.name_prefix}-sg-mgmt"
  description = "Management: RDP from trusted CIDR"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "RDP from trusted CIDR"
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = [var.mgmt_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-sg-mgmt" })
}
