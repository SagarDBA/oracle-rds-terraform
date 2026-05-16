# =============================================================================
# Development Environment — Example Values
# All values below are for demonstration purposes only.
# Replace with your actual project values before deploying.
# =============================================================================

# ── Project ───────────────────────────────────────────────────────────────────
project     = "myapp"
environment = "dev"
region      = "us-east-1"

# ── Network ───────────────────────────────────────────────────────────────────
vpc_cidr             = "10.10.0.0/16"
private_subnet_cidrs = ["10.10.1.0/24", "10.10.2.0/24"]
availability_zones   = ["us-east-1a", "us-east-1b"]

# ── Database ──────────────────────────────────────────────────────────────────
db_identifier   = "myapp-oracle-dev"
db_name         = "MYAPPDB"
engine_version  = "19.0.0.0.ru-2024-07.rur-2024-07.r1"
license_model   = "license-included"

# Dev sizing — minimal footprint to reduce cost
instance_class        = "db.t3.medium"
storage_gb            = 100
storage_type          = "gp3"
multi_az              = false
backup_retention_days = 1
deletion_protection   = false

# db_username and db_password are NOT set here.
# They are injected at runtime via:
#   TF_VAR_DB_USERNAME and TF_VAR_DB_PASSWORD GitHub Secrets
