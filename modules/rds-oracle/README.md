# Module: rds-oracle

Provisions an AWS RDS Oracle SE2 19c instance with enhanced monitoring, Performance Insights, automated backups, and a custom parameter group.

## What it creates

| Resource | Purpose |
|----------|---------|
| `aws_db_instance` | The Oracle RDS instance |
| `aws_db_parameter_group` | Oracle 19c parameter group (open_cursors, processes) |
| `aws_iam_role` | Enhanced Monitoring IAM role |
| `aws_iam_role_policy_attachment` | Attaches AmazonRDSEnhancedMonitoringRole |

## Inputs

See `variables.tf` for the full typed, described variable list.

## Outputs

| Output | Description |
|--------|-------------|
| `rds_arn` | ARN of the RDS instance |
| `rds_endpoint` | Connection hostname |
| `rds_port` | Oracle listener port (1521) |
| `rds_db_name` | Oracle SID |
| `rds_identifier` | RDS instance identifier |
| `rds_resource_id` | Resource ID for IAM policies |

## Connect with SQL*Plus

```bash
sqlplus <username>/<password>@//<endpoint>:1521/<SID>
```

## Notes

- Minimum 100 GB storage required for Oracle on RDS
- `deletion_protection = true` is strongly recommended for UAT and production
- Enhanced monitoring runs at 60-second granularity
- CloudWatch log exports enabled: alert, audit, listener, trace
