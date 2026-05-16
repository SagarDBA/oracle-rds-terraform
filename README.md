# oracle-rds-terraform

> **Self-Service Oracle Database Provisioning on AWS — GitOps-Driven, Zero DBA Intervention**

![Terraform](https://img.shields.io/badge/Terraform-1.7%2B-7B42BC?logo=terraform)
![AWS](https://img.shields.io/badge/AWS-RDS%20Oracle-FF9900?logo=amazon-aws)
![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-CI%2FCD-2088FF?logo=github-actions)
![License](https://img.shields.io/badge/License-MIT-green)
![Status](https://img.shields.io/badge/Status-Portfolio%20Demo-blue)

---

> ⚠️ **Portfolio Disclaimer:** This repository is a sanitized demonstration of a real-world GitOps pipeline pattern. All values are examples. Production deployments require additional security hardening, compliance controls, and organizational approval workflows.

---

## What This Solves

In traditional database teams, provisioning a new Oracle database involves:

- A developer raising a ticket to the DBA team
- The DBA manually provisioning the instance in the AWS Console or via ad-hoc scripts
- Back-and-forth over sizing, network placement, and naming
- Days of lead time for what is fundamentally a repeatable, parameterized task

**This repository eliminates that bottleneck entirely.**

Application teams provision their own Oracle RDS instances by committing a single `.tfvars` configuration file to Git. The rest — VPC wiring, security group rules, subnet group creation, parameter groups, backup policies, tagging — is handled automatically by the pipeline. The DBA team retains governance through code review on the Pull Request, not by being a manual execution bottleneck.

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          DEVELOPER WORKFLOW                              │
│                                                                          │
│   1. Fork / branch repo                                                  │
│   2. Edit environments/<env>/terraform.tfvars with DB requirements       │
│   3. Open Pull Request → GitHub Actions runs Terraform Plan             │
│   4. DBA reviews plan output in PR comment                               │
│   5. Merge to main → GitHub Actions runs Terraform Apply                │
│   6. RDS Oracle instance provisioned automatically                       │
└────────────────────────────────┬────────────────────────────────────────┘
                                 │
                    ┌────────────▼────────────┐
                    │     GitHub Actions       │
                    │  ┌─────────────────────┐│
                    │  │  terraform-plan.yml  ││  ← triggers on PR
                    │  │  terraform-apply.yml ││  ← triggers on merge
                    │  └─────────────────────┘│
                    └────────────┬────────────┘
                                 │ OIDC / AWS Secrets
                    ┌────────────▼────────────┐
                    │       AWS Account        │
                    │                          │
                    │  ┌──────────────────┐   │
                    │  │   VPC Module     │   │
                    │  │ Private subnets  │   │
                    │  │ DB Subnet Group  │   │
                    │  └────────┬─────────┘   │
                    │           │              │
                    │  ┌────────▼─────────┐   │
                    │  │  Security Group  │   │
                    │  │  Port 1521 only  │   │
                    │  └────────┬─────────┘   │
                    │           │              │
                    │  ┌────────▼─────────┐   │
                    │  │  RDS Oracle SE2  │   │
                    │  │  Multi-AZ / gp3  │   │
                    │  │  Encrypted KMS   │   │
                    │  └──────────────────┘   │
                    │                          │
                    │  ┌──────────────────┐   │
                    │  │  S3 Remote State │   │
                    │  │  (per env key)   │   │
                    │  └──────────────────┘   │
                    └──────────────────────────┘
```

---

## Repository Structure

```
oracle-rds-terraform/
├── README.md                          # You are here
├── .gitignore                         # Excludes state files, .terraform/, secrets
├── .github/
│   └── workflows/
│       ├── terraform-plan.yml         # Runs on Pull Request — posts plan as PR comment
│       └── terraform-apply.yml        # Runs on merge to main — provisions the database
├── modules/
│   ├── vpc/                           # VPC, private subnets, DB subnet group
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── output.tf
│   ├── security-groups/               # Oracle port 1521 inbound from VPC only
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── output.tf
│   └── rds-oracle/                    # Core Oracle RDS module
│       ├── main.tf
│       ├── variables.tf
│       ├── output.tf
│       └── README.md
├── environments/
│   ├── dev/                           # Development environment
│   │   ├── main.tf
│   │   ├── backend.tf
│   │   └── terraform.tfvars
│   ├── uat/                           # User Acceptance Testing
│   │   ├── main.tf
│   │   ├── backend.tf
│   │   └── terraform.tfvars
│   └── prod/                          # Production
│       ├── main.tf
│       ├── backend.tf
│       └── terraform.tfvars
├── scripts/
│   └── validate-tfvars.sh             # Pre-flight tfvars validation
└── docs/
    └── architecture.md                # Extended architecture documentation
```

---

## How It Works — The GitOps Flow

| Step | Who | Action |
|------|-----|--------|
| 1 | Developer | Branch from `main`, edit `environments/<env>/terraform.tfvars` |
| 2 | Developer | Open a Pull Request |
| 3 | GitHub Actions | Runs `terraform plan` — output posted as a PR comment |
| 4 | DBA / Lead | Reviews the plan. Approves or requests changes |
| 5 | Developer | Merges PR to `main` |
| 6 | GitHub Actions | Runs `terraform apply` using the approved plan |
| 7 | GitHub Actions | Posts success/failure notification with RDS endpoint |
| 8 | Developer | Connects to database using the endpoint from the job summary |

---

## Prerequisites

### Local Development
- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.7.0
- [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate credentials
- [Git](https://git-scm.com/)

### AWS Account Setup
You need the following created **before** running the pipeline:

1. **S3 bucket** for Terraform remote state — one per environment recommended
   ```
   aws s3 mb s3://my-org-tf-state-oracle-dev --region us-east-1
   ```

2. **GitHub Actions IAM Role** (OIDC preferred — no static keys)
   - Trust policy allowing `token.actions.githubusercontent.com`
   - Permissions: `AmazonRDSFullAccess`, `AmazonVPCFullAccess`, `AmazonS3FullAccess` (scoped to state bucket)

3. **GitHub Repository Secrets**

   | Secret | Description |
   |--------|-------------|
   | `AWS_ROLE_ARN` | ARN of the IAM role GitHub Actions will assume |
   | `AWS_REGION` | AWS region (e.g. `us-east-1`) |
   | `TF_STATE_BUCKET` | S3 bucket name for Terraform state |
   | `TF_VAR_DB_PASSWORD` | Oracle master password (min 8 chars, must contain uppercase, number, special char) |
   | `TF_VAR_DB_USERNAME` | Oracle master username |

---

## Provisioning a New Database

### Step 1 — Choose your environment and edit the tfvars

```bash
# Clone the repo
git clone https://github.com/your-org/oracle-rds-terraform.git
cd oracle-rds-terraform

# Branch for your change
git checkout -b provision/myapp-oracle-dev

# Edit the dev tfvars
vi environments/dev/terraform.tfvars
```

**`environments/dev/terraform.tfvars` example:**
```hcl
# ── Project ──────────────────────────────────────
project     = "myapp"
environment = "dev"
region      = "us-east-1"

# ── Network ──────────────────────────────────────
vpc_cidr             = "10.10.0.0/16"
private_subnet_cidrs = ["10.10.1.0/24", "10.10.2.0/24"]
availability_zones   = ["us-east-1a", "us-east-1b"]

# ── Database ─────────────────────────────────────
db_identifier   = "myapp-oracle-dev"
db_name         = "MYAPPDB"
engine_version  = "19.0.0.0.ru-2024-07.rur-2024-07.r1"
instance_class  = "db.t3.medium"
storage_gb      = 100
multi_az        = false
license_model   = "license-included"   # oracle-se2 only

# db_username and db_password come from GitHub Secrets at runtime
```

### Step 2 — Validate locally (optional)

```bash
cd environments/dev
terraform init -backend=false
terraform validate
```

### Step 3 — Open a Pull Request

```bash
git add environments/dev/terraform.tfvars
git commit -m "provision: myapp Oracle dev database"
git push origin provision/myapp-oracle-dev
# Open PR → GitHub Actions posts the plan as a comment
```

### Step 4 — Review and Merge

The DBA reviews the plan comment on the PR. Once approved and merged, `terraform-apply.yml` runs automatically. The RDS endpoint appears in the GitHub Actions job summary within ~15 minutes.

---

## Variables Reference

### Root-Level Variables (all environments share these)

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `project` | `string` | — | Project/application name. Used in all resource names and tags |
| `environment` | `string` | — | Environment name: `dev`, `uat`, or `prod` |
| `region` | `string` | `us-east-1` | AWS region to deploy into |
| `vpc_cidr` | `string` | `10.0.0.0/16` | CIDR block for the VPC |
| `private_subnet_cidrs` | `list(string)` | — | List of CIDR blocks for private subnets (min 2 for Multi-AZ) |
| `availability_zones` | `list(string)` | — | Availability zones for subnets |
| `db_identifier` | `string` | — | RDS instance identifier (lowercase, hyphens only) |
| `db_name` | `string` | — | Oracle SID / database name (uppercase, max 8 chars) |
| `engine_version` | `string` | — | Oracle engine version string (see [AWS docs](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_Oracle.html)) |
| `instance_class` | `string` | — | RDS instance class (e.g. `db.t3.medium`, `db.m5.large`) |
| `storage_gb` | `number` | `100` | Allocated storage in GB (minimum 100 for Oracle) |
| `multi_az` | `bool` | `false` | Enable Multi-AZ standby deployment |
| `license_model` | `string` | `license-included` | `license-included` (SE2) or `bring-your-own-license` (EE) |
| `backup_retention_days` | `number` | `7` | Automated backup retention period in days |
| `deletion_protection` | `bool` | `true` | Prevent accidental deletion of the RDS instance |
| `db_username` | `string` | — | Master DB username. Injected from `TF_VAR_DB_USERNAME` secret |
| `db_password` | `string` | — | Master DB password. Injected from `TF_VAR_DB_PASSWORD` secret |

### Environment Sizing Guide

| Environment | Instance Class | Storage | Multi-AZ | Backup Retention |
|-------------|---------------|---------|----------|-----------------|
| `dev` | `db.t3.medium` | 100 GB gp3 | No | 1 day |
| `uat` | `db.m5.large` | 200 GB gp3 | No | 7 days |
| `prod` | `db.m5.xlarge` | 500 GB io1 | Yes | 30 days |

---

## GitHub Actions Workflows

### `terraform-plan.yml` — Pull Request Gate

Triggers on every Pull Request targeting `main`. Purpose: give DBA reviewers a formatted, human-readable view of exactly what will change before any merge.

```
PR opened/updated
      │
      ▼
aws configure (OIDC)
      │
      ▼
terraform init (S3 backend)
      │
      ▼
terraform validate
      │
      ▼
terraform plan -detailed-exitcode
      │
      ├── Exit 0 (no changes) → posts "✅ No changes" comment
      ├── Exit 1 (error)      → fails the PR check
      └── Exit 2 (changes)    → posts full plan as collapsible PR comment
```

### `terraform-apply.yml` — Merge to Main

Triggers on merge to `main` when files under `environments/**` change. Applies the previously reviewed plan.

```
Merge to main
      │
      ▼
aws configure (OIDC)
      │
      ▼
terraform init + plan (re-runs for safety)
      │
      ▼
terraform apply -auto-approve
      │
      ├── Success → posts RDS endpoint + ARN to Job Summary
      └── Failure → posts error and exits non-zero (alerts team)
```

---

## Security Considerations

| Area | Implementation |
|------|---------------|
| **Credentials** | OIDC token exchange with AWS — no static access keys stored |
| **Network** | RDS placed in private subnets only — no public accessibility |
| **Port access** | Security group restricts Oracle port 1521 to VPC CIDR only |
| **Encryption** | Storage encrypted at rest using AWS-managed KMS key |
| **State file** | Terraform state stored in S3 with server-side encryption |
| **Secrets** | DB password injected via `TF_VAR_DB_PASSWORD` GitHub Secret — never in code |
| **Deletion protection** | `deletion_protection = true` in UAT and prod environments |
| **Backup** | Automated backups enabled with configurable retention |

> **Additional hardening for production:** Enable AWS KMS Customer Managed Keys (CMK), enable RDS Enhanced Monitoring, configure CloudWatch alarms, enable AWS Config rules for RDS compliance, restrict IAM role permissions to least-privilege, enable VPC Flow Logs.

---

## Technology Stack

| Technology | Version | Purpose |
|-----------|---------|---------|
| Terraform | >= 1.7.0 | Infrastructure as Code |
| AWS Provider | 6.41.0 | AWS resource management |
| AWS RDS | Oracle SE2 19c | Database engine |
| AWS VPC | — | Network isolation |
| GitHub Actions | — | CI/CD pipeline |
| AWS OIDC | — | Keyless CI/CD authentication |
| S3 | — | Terraform remote state |

---

## Author

**Sagar V Thosar** — Senior Oracle DBA & Cloud Database Architect  
13 years of experience in database architecture, automation, and cloud infrastructure.

---

*Built to demonstrate GitOps-driven self-service database provisioning — eliminating the DBA provisioning bottleneck through Infrastructure as Code.*
