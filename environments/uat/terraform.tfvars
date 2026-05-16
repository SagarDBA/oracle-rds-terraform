# =============================================================================
# UAT Environment — Example Values
# =============================================================================

project     = "myapp"
environment = "uat"
region      = "us-east-1"

vpc_cidr             = "10.20.0.0/16"
private_subnet_cidrs = ["10.20.1.0/24", "10.20.2.0/24"]
availability_zones   = ["us-east-1a", "us-east-1b"]

db_identifier   = "myapp-oracle-uat"
db_name         = "MYAPPUAT"
engine_version  = "19.0.0.0.ru-2024-07.rur-2024-07.r1"
license_model   = "license-included"

instance_class        = "db.m5.large"
storage_gb            = 200
storage_type          = "gp3"
multi_az              = false
backup_retention_days = 7
deletion_protection   = true
