# Terraform settings and providers
terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    tls = { # generates the SSH key pair
      source  = "hashicorp/tls"
      version = ">= 4.0"
    }
    local = { # writes the private key to a local file
      source  = "hashicorp/local"
      version = ">= 2.4"
    }
  }
}

# AWS credentials come from the environment (aws login / aws configure),
# never from this file
provider "aws" {
  region = var.aws_region
}
