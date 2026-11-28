# The default VPC: its subnets are public, so the instance gets a public IP
data "aws_vpc" "default" {
  default = true
}

# Firewall for the builder instance
resource "aws_security_group" "builder_sg" {
  name        = "builder-sg"
  description = "SSH and app port from my IP only"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description = "Python app"
    from_port   = 5001
    to_port     = 5001
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  egress {
    description = "All outbound traffic (apt, Docker Hub, GitHub)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # all protocols
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "builder-sg"
  }
}
