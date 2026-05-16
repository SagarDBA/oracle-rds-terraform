variable "project" { type = string; description = "Project name" }
variable "environment" { type = string; description = "Environment name" }
variable "region" { type = string; default = "us-east-1"; description = "AWS region" }
variable "vpc_cidr" { type = string; description = "VPC CIDR block" }
variable "private_subnet_cidrs" { type = list(string); description = "Private subnet CIDRs" }
variable "availability_zones" { type = list(string); description = "Availability zones" }
variable "db_identifier" { type = string; description = "RDS instance identifier" }
variable "db_name" { type = string; description = "Oracle SID / database name" }
variable "engine_version" { type = string; description = "Oracle engine version" }
variable "license_model" { type = string; default = "license-included"; description = "Oracle license model" }
variable "instance_class" { type = string; description = "RDS instance class" }
variable "storage_gb" { type = number; default = 100; description = "Allocated storage in GB" }
variable "storage_type" { type = string; default = "gp3"; description = "Storage type" }
variable "multi_az" { type = bool; default = false; description = "Enable Multi-AZ" }
variable "backup_retention_days" { type = number; default = 7; description = "Backup retention days" }
variable "deletion_protection" { type = bool; default = true; description = "Enable deletion protection" }
variable "db_username" { type = string; sensitive = true; description = "Oracle master username" }
variable "db_password" { type = string; sensitive = true; description = "Oracle master password" }
