output "bucket" {
  description = "State bucket name. Copy into terraform/backend.hcl."
  value       = aws_s3_bucket.state.id
}
