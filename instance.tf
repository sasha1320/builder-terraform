# Latest Ubuntu 22.04 image from Canonical (official owner ID)
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_instance" "builder" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.builder_key.key_name
  vpc_security_group_ids      = [aws_security_group.builder_sg.id]
  associate_public_ip_address = true

  # Runs once on first boot: installs Docker and Docker Compose
  user_data = file("${path.module}/install-docker.sh")

  root_block_device {
    volume_size = 20 # GB, room for Docker images
  }

  tags = {
    Name = "builder"
  }

  # Make Terraform wait until the install script has finished,
  # then check that Docker really works
  connection {
    type        = "ssh"
    host        = self.public_ip
    user        = "ubuntu"
    private_key = tls_private_key.ssh_key.private_key_pem
  }

  provisioner "remote-exec" {
    inline = [
      "cloud-init status --wait",
      "sudo docker --version",
      "sudo docker compose version",
    ]
  }
}
