terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.41.0"
    }
  }

  # Backend config is passed at runtime via -backend-config flags in CI
  # or via: terraform init -backend-config="bucket=..." -backend-config="key=..."
  backend "s3" {}
}

provider "aws" {
  region = var.region
}
