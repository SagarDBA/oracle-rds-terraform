output "rds_security_group_id" {
  description = "ID of the Oracle RDS security group"
  value       = aws_security_group.oracle_rds.id
}
