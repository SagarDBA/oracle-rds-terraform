# =============================================================================
# Production Environment — Example Values
# =============================================================================

project     = "myapp"
environment = "prod"
region      = "us-east-1"

vpc_cidr             = "10.30.0.0/16"
private_subnet_cidrs = ["10.30.1.0/24", "10.30.2.0/24"]
availability_zones   = ["us-east-1a", "us-east-1b"]

db_identifier   = "myapp-oracle-prod"
db_name         = "MYAPPPRD"
engine_version  = "19.0.0.0.ru-2024-07.rur-2024-07.r1"
license_model   = "license-included"

# Production: larger instance, io1 storage, Multi-AZ, 30-day backups
instance_class        = "db.m5.xlarge"
storage_gb            = 500
storage_type          = "io1"
multi_az              = true
backup_retention_days = 30
deletion_protection   = true
