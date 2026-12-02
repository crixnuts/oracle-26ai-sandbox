variable "aws_profile" {
  description = "Name of your existing AWS CLI profile."
  type        = string
}

variable "aws_region" {
  description = "AWS region for the state bucket (use the same region as the main config)."
  type        = string
}

variable "bucket_prefix" {
  description = "Prefix for the state bucket name. The account ID and region are appended."
  type        = string
  default     = "oracle-sandbox-tfstate"
}
