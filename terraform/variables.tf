variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-southeast-2"

  validation {
    condition     = var.aws_region == "ap-southeast-2"
    error_message = "This assessment must use the Sydney region."
  }
}

variable "instance_type" {
  description = "EC2 instance type for assessment servers"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Ubuntu 24.04 LTS AMI ID in Sydney"
  type        = string
  default     = "ami-086edc449e231b99d"

  validation {
    condition     = can(regex("^ami-([0-9a-f]{8}|[0-9a-f]{17})$", var.ami_id))
    error_message = "Enter a valid AMI ID."
  }
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB"
  type        = number
  default     = 8

  validation {
    condition     = var.root_volume_size >= 8 && floor(var.root_volume_size) == var.root_volume_size
    error_message = "Root volume size must be a whole number of at least 8 GiB."
  }
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "Assessment"
}

variable "admin_cidr" {
  description = "Administrator public IPv4 CIDR allowed to SSH"
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.admin_cidr)) &&
      endswith(var.admin_cidr, "/32")
    )
    error_message = "Administrator CIDR must be a valid IPv4 address with a /32 prefix."
  }
}
