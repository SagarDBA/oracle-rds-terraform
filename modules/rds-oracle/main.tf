resource "aws_db_parameter_group" "oracle" {
  name        = "${var.project}-${var.environment}-oracle-19c-params"
  family      = "oracle-se2-19"
  description = "Oracle SE2 19c parameter group for ${var.project} ${var.environment}"

  parameter {
    name  = "open_cursors"
    value = "300"
  }

  parameter {
    name  = "processes"
    value = "300"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project}-${var.environment}-oracle-params"
  })
}

resource "aws_db_instance" "oracle" {
  # ── Identity ───────────────────────────────────────────────────────────────
  identifier = var.db_identifier
  db_name    = var.db_name

  # ── Engine ────────────────────────────────────────────────────────────────
  engine                      = "oracle-se2"
  engine_version              = var.engine_version
  license_model               = var.license_model
  character_set_name          = "AL32UTF8"
  nchar_character_set_name    = "AL16UTF16"

  # ── Compute & Storage ─────────────────────────────────────────────────────
  instance_class        = var.instance_class
  allocated_storage     = var.storage_gb
  max_allocated_storage = var.storage_gb * 2   # Enable storage autoscaling up to 2x
  storage_type          = var.storage_type
  storage_encrypted     = true

  # ── Credentials ───────────────────────────────────────────────────────────
  username = var.db_username
  password = var.db_password

  # ── Network ───────────────────────────────────────────────────────────────
  db_subnet_group_name   = var.db_subnet_group_name
  vpc_security_group_ids = [var.security_group_id]
  multi_az               = var.multi_az
  publicly_accessible    = false
  port                   = 1521

  # ── Parameter Group ───────────────────────────────────────────────────────
  parameter_group_name = aws_db_parameter_group.oracle.name

  # ── Backup & Maintenance ──────────────────────────────────────────────────
  backup_retention_period   = var.backup_retention_days
  backup_window             = "02:00-03:00"
  maintenance_window        = "sun:04:00-sun:05:00"
  copy_tags_to_snapshot     = true
  delete_automated_backups  = false

  # ── Protection ────────────────────────────────────────────────────────────
  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.deletion_protection ? false : true
  final_snapshot_identifier = var.deletion_protection ? "${var.db_identifier}-final-snapshot" : null

  # ── Monitoring ────────────────────────────────────────────────────────────
  monitoring_interval             = 60
  monitoring_role_arn             = aws_iam_role.rds_monitoring.arn
  performance_insights_enabled    = true
  performance_insights_retention_period = 7
  enabled_cloudwatch_logs_exports = ["alert", "audit", "listener", "trace"]

  tags = merge(var.common_tags, {
    Name   = "${var.project}-${var.environment}-oracle-rds"
    Engine = "Oracle-SE2-19c"
  })

  depends_on = [aws_db_parameter_group.oracle]
}

# ── Enhanced Monitoring IAM Role ──────────────────────────────────────────────
resource "aws_iam_role" "rds_monitoring" {
  name               = "${var.project}-${var.environment}-rds-monitoring-role"
  assume_role_policy = data.aws_iam_policy_document.rds_monitoring_assume.json

  tags = var.common_tags
}

data "aws_iam_policy_document" "rds_monitoring_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}
