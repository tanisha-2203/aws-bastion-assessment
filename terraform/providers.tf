# Define Terraform and its required AWS provider
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS provider
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "aws-bastion-assessment"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}
