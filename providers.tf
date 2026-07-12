terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # For a resume project, local state is fine.
  # In a real team setup you'd use an S3 backend + DynamoDB lock table instead.
}

provider "aws" {
  region = var.aws_region
}
