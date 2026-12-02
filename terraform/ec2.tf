data "aws_ssm_parameter" "ami" {
  name = var.ami_ssm_parameter
}

resource "aws_instance" "oracle" {
  ami                         = data.aws_ssm_parameter.ami.value
  instance_type               = var.instance_type
  subnet_id                   = local.subnet_id
  vpc_security_group_ids      = [aws_security_group.this.id]
  iam_instance_profile        = aws_iam_instance_profile.instance.name
  associate_public_ip_address = true

  # The password itself is NOT in user-data; the script fetches it from SSM.
  user_data = templatefile("${path.module}/../scripts/user-data.sh.tftpl", {
    password_param = aws_ssm_parameter.db_password.name
    oracle_image   = var.oracle_image
  })

  # user-data only runs on first boot; editing it must not rebuild the box
  # (and wipe the database).
  user_data_replace_on_change = false

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 only
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size_gb
    encrypted             = true
    delete_on_termination = true
  }

  tags = { Name = var.name }

  # Without this, every new AL2023 release would replace the instance.
  lifecycle {
    ignore_changes = [ami, user_data]
  }

  depends_on = [
    aws_iam_role_policy.read_password,
    aws_iam_role_policy_attachment.ssm_core,
  ]
}
