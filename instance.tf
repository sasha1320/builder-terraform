# Latest image that matches the filter, from the given owner
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = [var.ami_owner]

  filter {
    name   = "name"
    values = [var.ami_name_filter]
  }
}

# One instance per name in var.instance_names (for_each).
# All instances share the same SSH key and security group.
resource "aws_instance" "builder" {
  for_each = var.instance_names

  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.builder_key.key_name
  vpc_security_group_ids      = [aws_security_group.builder_sg.id]
  associate_public_ip_address = true

  # Runs once on the first boot: installs Docker and Docker Compose.
  # The result is written to /home/ubuntu/docker-install.log
  user_data = file("${path.module}/${var.user_data_file}")

  root_block_device {
    volume_size = var.root_volume_size
  }

  tags = merge(var.tags, { Name = each.key })
}
