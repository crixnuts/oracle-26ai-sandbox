# The DB password is intentionally NOT an output. Use `make password`.

output "instance_id" {
  description = "EC2 instance ID (used by the Makefile and SSM)."
  value       = aws_instance.oracle.id
}

output "aws_profile" {
  description = "AWS CLI profile in use (consumed by the Makefile)."
  value       = var.aws_profile
}

output "aws_region" {
  description = "AWS region in use (consumed by the Makefile)."
  value       = var.aws_region
}

output "password_parameter" {
  description = "SSM parameter name holding the DB password."
  value       = aws_ssm_parameter.db_password.name
}

output "connect_string" {
  description = "Connection string once `make connect` is running."
  value       = "localhost:1521/FREEPDB1"
}
