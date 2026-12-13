# The default VPC: its subnets are public, so the instance gets a public IP
data "aws_vpc" "default" {
  default = true
}

# Firewall for the builder instance
resource "aws_security_group" "builder_sg" {
  name        = "${var.name_prefix}-sg"
  description = "Open ports from my IP only"
  vpc_id      = data.aws_vpc.default.id

  # One ingress rule per port in var.ingress_ports, all limited to my IP
  dynamic "ingress" {
    for_each = var.ingress_ports
    content {
      description = ingress.key
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = [var.my_ip]
    }
  }

  egress {
    description = "All outbound traffic (apt, Docker Hub, GitHub)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # all protocols
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-sg" })
}
