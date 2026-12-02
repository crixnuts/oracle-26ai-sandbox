# Partial configuration: bucket, key, region and profile live in the
# gitignored backend.hcl (see backend.hcl.example).
terraform {
  backend "s3" {}
}
