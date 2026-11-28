variable "aws_region" {
  description = "AWS region for the builder instance"
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 size. t3.micro is enough to build and run one small container"
  default     = "t3.micro"
}

variable "my_ip" {
  description = "My public IP in CIDR form (x.x.x.x/32). Only this IP can reach SSH and the app. Set it in terraform.tfvars"
  type        = string
}
