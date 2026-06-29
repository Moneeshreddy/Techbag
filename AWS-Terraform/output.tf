output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "The IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "The IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

output "nat_gateway_ids" {
  description = "The IDs of the NAT gateways"
  value       = aws_nat_gateway.nat[*].id
}

output "internet_gateway_id" {
  description = "The ID of the internet gateway"
  value       = aws_internet_gateway.igw.id
}

output "public_route_table_id" {
  description = "The ID of the public route table"
  value       = aws_default_route_table.default.id
}

output "private_route_table_ids" {
  description = "The IDs of the private route tables"
  value       = aws_route_table.private[*].id
}

output "public_eips" {
  description = "List of Elastic IPs for NAT Gateways"
  value       = aws_eip.nat[*].public_ip
}


#LOAD BALANCER

output "load_balancer_arn" {
  description = "The ARN of the Load Balancer"
  value       = aws_lb.load_balancer.arn
}

output "load_balancer_dns_name" {
  description = "The DNS name of the Load Balancer"
  value       = aws_lb.load_balancer.dns_name
}

output "load_balancer_zone_id" {
  description = "The Zone ID of the Load Balancer"
  value       = aws_lb.load_balancer.zone_id
}

output "security_group_id" {
  description = "The ID of the Load Balancer Security Group"
  value       = aws_security_group.lb_sg.id
}

output "target_group_arn" {
  description = "The ARN of the Target Group"
  value       = aws_lb_target_group.tg.arn
}


#EC2

# Output the allocation ID of the Elastic IP
output "ec2_elastic_ip_allocation_id" {
  description = "Allocation ID of the Elastic IP associated with the EC2 instance"
  value       = aws_eip.master.id
}

# Output the instance ID of the EC2 instance
output "ec2_instance_id" {
  description = "The ID of the EC2 instance"
  value       = aws_instance.master.id
}

# Output the AMI ID used for the EC2 instance
output "ec2_ami_id" {
  description = "The AMI ID used for the EC2 instance"
  value       = aws_instance.master.ami
}

# Output the instance type of the EC2 instance
output "ec2_instance_type" {
  description = "The instance type of the EC2 instance"
  value       = aws_instance.master.instance_type
}

# Output the IAM Role name attached to the EC2 instance
output "ec2_iam_role_name" {
  description = "The IAM Role assigned to the EC2 instance"
  value       = aws_iam_role.ec2_iam_role.name
}

# Output the IAM Instance Profile attached to the EC2 instance
output "ec2_instance_profile_name" {
  description = "The IAM Instance Profile attached to the EC2 instance"
  value       = aws_iam_instance_profile.ec2_instance_profile.name
}

# Output the security group ID assigned to the EC2 instance
output "ec2_security_group_id" {
  description = "The security group ID assigned to the EC2 instance"
  value       = aws_security_group.lb_sg.id
}

# Output the subnet ID where the EC2 instance is launched
output "ec2_subnet_id" {
  description = "The subnet ID where the EC2 instance is launched"
  value       = aws_instance.master.subnet_id
}

# Output the private key file path for SSH access
output "ssh_private_key_path" {
  description = "The path to the generated SSH private key"
  value       = local_file.ssh_key.filename
  sensitive   = true
}

# Output the generated public SSH key
output "ssh_public_key" {
  description = "The generated SSH public key"
  value       = tls_private_key.ssh_server.public_key_openssh
  sensitive   = true
}

# Output the private SSH key content
output "ssh_private_key_content" {
  description = "The content of the private SSH key"
  value       = tls_private_key.ssh_server.private_key_pem
  sensitive   = true
}

# Output the name of the key pair created
output "ec2_key_pair_name" {
  description = "The name of the key pair used for the EC2 instance"
  value       = aws_key_pair.main.key_name
}

# Output the environment (e.g., dev, prod)
output "environment" {
  description = "The environment being deployed (e.g., dev, prod)"
  value       = var.environment
}

# Output the EC2 key pair file name
output "ec2_key_pair_file" {
  description = "The file name of the EC2 key pair private key"
  value       = local_file.ssh_key.filename
}

# Output the SSM policy attachment for the EC2 instance
output "ec2_ssm_policy_arn" {
  description = "ARN of the Amazon SSM policy attached to the EC2 IAM role"
  value       = aws_iam_role_policy_attachment.ec2_ssm_policy_attachment.policy_arn
}

# Output the CloudWatch logging policy attachment for the EC2 instance
output "ec2_logging_policy_arn" {
  description = "ARN of the CloudWatch logging policy attached to the EC2 IAM role"
  value       = aws_iam_role_policy_attachment.ec2_logging_policy_attachment.policy_arn
}

# Output the EC2 Full Access policy attached to the EC2 instance
output "ec2_security_policy_arn" {
  description = "ARN of the EC2 Full Access policy attached to the EC2 IAM role"
  value       = aws_iam_role_policy_attachment.ec2_security_policy_attachment.policy_arn
}


output "ec2_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_eip.master.public_ip
}

