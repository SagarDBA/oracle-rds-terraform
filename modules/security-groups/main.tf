resource "aws_security_group" "oracle_rds" {
  name        = "${var.project}-${var.environment}-oracle-rds-sg"
  description = "Allow Oracle listener port 1521 inbound from within the VPC only"
  vpc_id      = var.vpc_id

  ingress {
    description = "Oracle listener from within VPC"
    from_port   = 1521
    to_port     = 1521
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    description = "Allow all outbound (required for RDS patching and monitoring)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.project}-${var.environment}-oracle-rds-sg"
  })
}
