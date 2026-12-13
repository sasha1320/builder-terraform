# All settings live here. Nothing is hard-coded in the resource files.
# Override any value in terraform.tfvars (that file is in .gitignore).

variable "aws_region" {
  description = "AWS region for the builder instance"
  type        = string
  default     = "us-east-1"
}

variable "name_prefix" {
  description = "Prefix for shared resources: <prefix>-key (SSH key pair) and <prefix>-sg (security group)"
  type        = string
  default     = "builder"
}

variable "instance_names" {
  description = "Names of the EC2 instances to create. One instance per name, e.g. [\"builder\", \"builder-2\"]"
  type        = set(string)
  default     = ["builder"]
}

variable "instance_type" {
  description = "EC2 size. t3.micro is enough to build and run one small container"
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Root disk size in GB (room for Docker images)"
  type        = number
  default     = 20
}

variable "ami_owner" {
  description = "Owner ID of the AMI (099720109477 = Canonical, the official Ubuntu publisher)"
  type        = string
  default     = "099720109477"
}

variable "ami_name_filter" {
  description = "Name pattern of the AMI; the most recent match is used"
  type        = string
  default     = "ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"
}

variable "ssh_user" {
  description = "Default user of the AMI, used in the ssh_command output"
  type        = string
  default     = "ubuntu"
}

variable "key_algorithm" {
  description = "Algorithm of the generated SSH key"
  type        = string
  default     = "RSA"
}

variable "key_bits" {
  description = "Size of the generated RSA key"
  type        = number
  default     = 4096
}

variable "private_key_filename" {
  description = "Where to save the private key on my machine (this file is in .gitignore)"
  type        = string
  default     = "builder_key.pem"
}

variable "my_ip" {
  description = "My public IP in CIDR form (x.x.x.x/32). Only this IP can reach the open ports. Set it in terraform.tfvars"
  type        = string
}

variable "ingress_ports" {
  description = "TCP ports open to my IP only"
  type        = map(number)
  default = {
    ssh = 22
    app = 5001
  }
}

variable "user_data_file" {
  description = "Script that runs on the first boot (installs Docker and Docker Compose)"
  type        = string
  default     = "install-docker.sh"
}

variable "tags" {
  description = "Tags added to every resource"
  type        = map(string)
  default = {
    Project   = "devops-final-exam"
    ManagedBy = "terraform"
  }
}
