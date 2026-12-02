# Alphanumeric only, so it is safe in shell, connect strings and SQL*Plus.
# Oracle requires a mix of cases and digits; min_* guarantees that.
resource "random_password" "db" {
  length      = 24
  special     = false
  min_upper   = 2
  min_lower   = 2
  min_numeric = 2
}

# NOTE: the value also ends up in Terraform state (encrypted in S3).
resource "aws_ssm_parameter" "db_password" {
  name        = "/${var.name}/db/password"
  description = "SYS/SYSTEM/PDBADMIN password for the Oracle Free container"
  type        = "SecureString"
  value       = random_password.db.result
}
