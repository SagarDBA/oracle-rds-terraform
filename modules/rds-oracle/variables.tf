variable "db_identifier" {
  description = "Unique identifier for the RDS instance (lowercase, hyphens allowed)"
  type        = string
}

variable "db_name" {
  description = "Oracle SID / database name (uppercase, max 8 characters, letters and numbers only)"
  type        = string

  validation {
    condition     = length(var.db_name) <= 8 && can(regex("^[A-Z][A-Z0-9]*$", var.db_name))
    error_message = "db_name must be uppercase, max 8 characters, start with a letter."
  }
}

variable "engine_version" {
  description = "Oracle engine version string. See: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_Oracle.html"
  type        = string
  default     = "19.0.0.0.ru-2024-07.rur-2024-07.r1"
}

variable "license_model" {
  description = "Oracle license model. Use 'license-included' for SE2, 'bring-your-own-license' for EE."
  type        = string
  default     = "license-included"

  validation {
    condition     = contains(["license-included", "bring-your-own-license"], var.license_model)
    error_message = "license_model must be 'license-included' or 'bring-your-own-license'."
  }
}

variable "instance_class" {
  description = "RDS instance class (e.g. db.t3.medium, db.m5.large, db.m5.xlarge)"
  type        = string
}

variable "storage_gb" {
  description = "Allocated storage in GB. Minimum 100 GB for Oracle."
  type        = number
  default     = 100

  validation {
    condition     = var.storage_gb >= 100
    error_message = "Oracle RDS requires a minimum of 100 GB allocated storage."
  }
}

variable "storage_type" {
  description = "Storage type: 'gp3' for standard workloads, 'io1' for high-IOPS production."
  type        = string
  default     = "gp3"

  validation {
    condition     = contains(["gp2", "gp3", "io1"], var.storage_type)
    error_message = "storage_type must be one of: gp2, gp3, io1."
  }
}

variable "multi_az" {
  description = "Enable Multi-AZ standby for high availability. Recommended true for UAT and production."
  type        = bool
  default     = false
}

variable "db_username" {
  description = "Master username for the Oracle RDS instance. Injected from GitHub Secrets at runtime."
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Master password for the Oracle RDS instance. Injected from GitHub Secrets at runtime."
  type        = string
  sensitive   = true
}

variable "db_subnet_group_name" {
  description = "Name of the DB subnet group (created by the vpc module)"
  type        = string
}

variable "security_group_id" {
  description = "ID of the security group to attach to the RDS instance"
  type        = string
}

variable "backup_retention_days" {
  description = "Number of days to retain automated backups (0 disables backups)"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Prevent accidental deletion. Set to false only for dev environments."
  type        = bool
  default     = true
}

variable "project" {
  description = "Project name used in resource naming and tagging"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev, uat, prod)"
  type        = string
}

variable "common_tags" {
  description = "Common tags applied to all resources in this module"
  type        = map(string)
  default     = {}
}
