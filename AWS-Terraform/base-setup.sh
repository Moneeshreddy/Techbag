#!/bin/bash
# Update packages and install necessary tools
yum update -y
yum install -y git binutils zip

#git
sudo yum install -y git

# Install Docker
sudo yum install -y docker
sudo service docker start
sudo usermod -aG docker ec2-user

# Install Python, pip, and Nginx
sudo yum install -y python3 python3-pip
