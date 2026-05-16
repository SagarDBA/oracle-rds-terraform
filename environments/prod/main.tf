locals {
  common_tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "Terraform"
    Repository  = "oracle-rds-terraform"
  }
}

module "vpc" {
  source = "../../modules/vpc"

  vpc_cidr             = var.vpc_cidr
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
  project              = var.project
  environment          = var.environment
  common_tags          = local.common_tags
}

module "security_groups" {
  source = "../../modules/security-groups"

  vpc_id      = module.vpc.vpc_id
  vpc_cidr    = var.vpc_cidr
  project     = var.project
  environment = var.environment
  common_tags = local.common_tags

  depends_on = [module.vpc]
}

module "rds_oracle" {
  source = "../../modules/rds-oracle"

  db_identifier         = var.db_identifier
  db_name               = var.db_name
  engine_version        = var.engine_version
  license_model         = var.license_model
  instance_class        = var.instance_class
  storage_gb            = var.storage_gb
  storage_type          = var.storage_type
  multi_az              = var.multi_az
  db_username           = var.db_username
  db_password           = var.db_password
  db_subnet_group_name  = module.vpc.db_subnet_group_name
  security_group_id     = module.security_groups.rds_security_group_id
  backup_retention_days = var.backup_retention_days
  deletion_protection   = var.deletion_protection
  project               = var.project
  environment           = var.environment
  common_tags           = local.common_tags

  depends_on = [module.vpc, module.security_groups]
}

# ── Outputs ───────────────────────────────────────────────────────────────────

output "rds_arn" {
  description = "ARN of the Oracle RDS instance"
  value       = module.rds_oracle.rds_arn
}

output "rds_endpoint" {
  description = "Oracle RDS connection endpoint"
  value       = module.rds_oracle.rds_endpoint
}

output "rds_port" {
  description = "Oracle listener port"
  value       = module.rds_oracle.rds_port
}

output "rds_db_name" {
  description = "Oracle SID"
  value       = module.rds_oracle.rds_db_name
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "rds_security_group_id" {
  description = "Security Group ID"
  value       = module.security_groups.rds_security_group_id
}
