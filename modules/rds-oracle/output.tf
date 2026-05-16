output "rds_arn" {
  description = "ARN of the Oracle RDS instance"
  value       = aws_db_instance.oracle.arn
}

output "rds_endpoint" {
  description = "Connection endpoint (hostname) for the Oracle RDS instance"
  value       = aws_db_instance.oracle.address
}

output "rds_port" {
  description = "Oracle listener port (1521)"
  value       = aws_db_instance.oracle.port
}

output "rds_db_name" {
  description = "Oracle SID / database name"
  value       = aws_db_instance.oracle.db_name
}

output "rds_identifier" {
  description = "RDS instance identifier"
  value       = aws_db_instance.oracle.identifier
}

output "rds_resource_id" {
  description = "RDS instance resource ID (used in IAM policies)"
  value       = aws_db_instance.oracle.resource_id
}
