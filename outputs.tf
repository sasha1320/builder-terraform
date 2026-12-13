# Outputs are maps: instance name -> value, so they work for one or many instances

output "builder_public_ips" {
  description = "Public IP of every instance"
  value       = { for name, inst in aws_instance.builder : name => inst.public_ip }
}

output "ssh_commands" {
  description = "Ready-to-use SSH command for every instance"
  value = {
    for name, inst in aws_instance.builder :
    name => "ssh -i ${var.private_key_filename} ${var.ssh_user}@${inst.public_ip}"
  }
}

output "ssh_private_key_path" {
  description = "Path to the generated private SSH key"
  value       = local_file.private_key.filename
  sensitive   = true
}

output "ssh_key_name" {
  description = "Name of the AWS SSH key pair"
  value       = aws_key_pair.builder_key.key_name
}

output "security_group_id" {
  description = "ID of the shared security group"
  value       = aws_security_group.builder_sg.id
}
