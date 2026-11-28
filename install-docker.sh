#!/bin/bash
# user_data script: runs as root on the first boot of the instance
set -e

apt-get update -y

# Official Docker install script: Docker Engine + Docker Compose plugin
curl -fsSL https://get.docker.com | sh

# Let the ubuntu user run docker without sudo
usermod -aG docker ubuntu

systemctl enable --now docker

# Proof for the exam: versions saved on the instance
docker --version > /home/ubuntu/docker-install.log
docker compose version >> /home/ubuntu/docker-install.log
