# Generate an SSH key pair
resource "tls_private_key" "ssh_key" {
  algorithm = var.key_algorithm
  rsa_bits  = var.key_bits
}

# Save the private key on my machine (the .pem file is in .gitignore)
resource "local_file" "private_key" {
  content         = tls_private_key.ssh_key.private_key_pem
  filename        = "${path.module}/${var.private_key_filename}"
  file_permission = "0600" # only the owner can read it, ssh requires this
}

# Upload the public key to AWS so the instance accepts it
resource "aws_key_pair" "builder_key" {
  key_name   = "${var.name_prefix}-key"
  public_key = tls_private_key.ssh_key.public_key_openssh

  tags = var.tags
}
