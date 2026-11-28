# builder-terraform

Terraform code for the **builder** EC2 instance from the DevOps final exam (Terraform task).

It creates one Ubuntu server in AWS with Docker and Docker Compose installed, an SSH key, and a security group that lets only my IP in.

## Status

| Part | Status |
|---|---|
| Terraform code (instance, key, security group, outputs, Docker install) | ✅ done |
| `terraform init` / `terraform validate` | ✅ pass |
| `terraform plan` / `terraform apply` | ⏳ **blocked**, see below |

### Blocker: AWS account verification

My AWS account is still "in verification". Every EC2 call is denied by AWS itself:

```
not authorized to perform: ec2:DescribeVpcs ... with an explicit deny in a service control policy
```

CloudShell shows: *"Your account verification is in progress"*. I opened a ticket with AWS Support.
This is not a problem in the code: the same error happens for a read-only call like `aws ec2 describe-vpcs`.
When the account is verified I will run `plan` and `apply` and add the screenshots here.

## What gets created

```mermaid
flowchart LR
    Me([My laptop<br/>my IP only]) -->|SSH :22| SG
    Me -->|HTTP :5001| SG
    subgraph AWS [AWS us-east-1 · default VPC]
        SG[Security group<br/>builder-sg] --> EC2[EC2 builder<br/>Ubuntu 22.04 · t3.micro<br/>Docker + Compose]
    end
    EC2 -->|all outbound| Internet[(apt · Docker Hub · GitHub)]
```

| File | What it does |
|---|---|
| `provider.tf` | AWS, TLS and Local providers; region from a variable |
| `vars.tf` | region (`us-east-1`), instance type (`t3.micro`), my IP |
| `key.tf` | generates an RSA 4096 key pair; private key saved to `builder_key.pem` (0600), public key uploaded to AWS as `builder-key` |
| `sg.tf` | security group: port 22 and 5001 only from my IP, all outbound allowed |
| `instance.tf` | the `builder` instance (latest Ubuntu 22.04 from Canonical), 20 GB disk |
| `install-docker.sh` | `user_data` script: installs Docker Engine + Docker Compose plugin on first boot |
| `outputs.tf` | public IP, private key path, key name, security group ID, ready SSH command |

### Docker install (bonus: automated)

- `user_data` runs `install-docker.sh` on the first boot.
- A `remote-exec` provisioner waits for it to finish (`cloud-init status --wait`) and then runs `docker --version` and `docker compose version`. If Docker is not working, `terraform apply` fails.
- The versions are also saved on the server in `/home/ubuntu/docker-install.log`.

### Security

- SSH and the app port are open **only to my IP** (`/32`), not to `0.0.0.0/0`.
- My IP is in `terraform.tfvars`, which is in `.gitignore`. The repo only has `terraform.tfvars.example`.
- The private key `builder_key.pem` and the state files are in `.gitignore`.
- AWS credentials are never in the code: they come from `aws login` in the terminal.
- Note: `tls_private_key` keeps the key in the Terraform state as well. That's why the state never goes to Git.

## How to run

```bash
# 1. Set your IP
cp terraform.tfvars.example terraform.tfvars
curl -s ifconfig.me   # put this IP into terraform.tfvars as "x.x.x.x/32"

# 2. AWS credentials for this terminal
aws login
eval "$(aws configure export-credentials --format env)"

# 3. Terraform
terraform init
terraform validate
terraform plan
terraform apply

# 4. Outputs
terraform output
terraform output ssh_private_key_path   # sensitive, shown only on request

# 5. Connect
ssh -i builder_key.pem ubuntu@<builder_public_ip>
docker --version && docker compose version

# 6. Clean up (to save money)
terraform destroy
```

## Git flow

Work is done in `feature/ec2-builder`, merged into `dev` with a Pull Request, and `dev` goes to `main` at the end of the project.
