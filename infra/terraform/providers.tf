terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
  # For team use, uncomment and set a unique bucket/table:
  # backend "s3" { bucket = "ORG-terraform-state" key = "sentinel/terraform.tfstate" region = "ap-south-1" dynamodb_table = "terraform-locks" encrypt = true }
}

provider "aws" { region = var.aws_region }
