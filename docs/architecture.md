# Architecture — oracle-rds-terraform

## Overview

This pipeline implements a **GitOps-driven self-service database provisioning** pattern for Oracle RDS on AWS. Application teams own the provisioning process; the DBA team retains governance through code review, not manual execution.

## Network Architecture

```
AWS Account
│
└── VPC (10.x.0.0/16)
    │
    ├── Private Subnet AZ-a (10.x.1.0/24)
    │   └── RDS Oracle (primary)
    │
    └── Private Subnet AZ-b (10.x.2.0/24)
        └── RDS Oracle (standby — Multi-AZ only)
```

- RDS instances have **no public IP** — accessible only from within the VPC
- Oracle port 1521 is restricted to VPC CIDR via security group

## State Management

Each environment maintains independent Terraform state in S3:

```
s3://<state-bucket>/
  oracle-rds/
    dev/terraform.tfstate
    uat/terraform.tfstate
    prod/terraform.tfstate
```

This means environments are completely independent — destroying dev has no impact on prod.

## Authentication

GitHub Actions authenticates to AWS using **OIDC token exchange** — no long-lived IAM access keys are stored. The workflow assumes a pre-created IAM role scoped to the specific GitHub repository and branch.

## Environment Promotion

Environments are not "promoted" — they are independently provisioned with different tfvars. A developer provisions `dev` first, validates the application, then provisions `uat` by editing the uat tfvars and opening another PR.

## Design Decisions

| Decision | Rationale |
|----------|-----------|
| One tfvars per environment | Clear separation; no complex workspace management |
| Modules shared across envs | Single source of truth for Oracle RDS resource definitions |
| Backend config at runtime | Avoids hardcoding bucket names in source control |
| `deletion_protection = true` in UAT/prod | Prevents accidental destruction via a mis-typed `terraform destroy` |
| Enhanced monitoring + Performance Insights | DBA observability without additional tooling |
| CloudWatch log exports | Audit trail for Oracle alert, audit, listener, and trace logs |
