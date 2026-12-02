variable "aws_profile" {
  description = "Name of your existing AWS CLI profile."
  type        = string
}

variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
}

variable "name" {
  description = "Name prefix for resources."
  type        = string
  default     = "oracle-sandbox"
}

variable "budget_email" {
  description = "Email address that receives AWS Budgets alerts."
  type        = string
}

variable "budget_limit_usd" {
  description = "Monthly budget limit in USD."
  type        = number
  default     = 8
}

variable "instance_type" {
  description = "EC2 instance type (x86_64). Oracle Free is capped at 2 CPU threads / 2 GB RAM, but 4 GB host RAM is comfortable."
  type        = string
  default     = "t3.medium"
}

variable "root_volume_size_gb" {
  description = "Root EBS volume size. Holds the OS, Docker image (~10 GB unpacked) and the database files."
  type        = number
  default     = 30
}

variable "create_vpc" {
  description = "Create a minimal new VPC (true) or use the account's default VPC (false)."
  type        = bool
  default     = false
}

variable "oracle_image" {
  description = "Oracle AI Database Free container image. Pin a version tag for repeatable builds."
  type        = string
  default     = "container-registry.oracle.com/database/free:latest"
}

variable "ami_ssm_parameter" {
  description = "Public SSM parameter that resolves to the Amazon Linux 2023 x86_64 AMI."
  type        = string
  default     = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}
