# vpc/variables.tf
variable "azs" {
  type        = list(string)
  description = "(optional) describe your variable"
  default     = ["us-east-1a", "us-east-1b"]
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.106.0.0/16"
}

variable "region" {
  description = "AWS region"
  default     = "us-east-1"
}

variable "vpc_tags" {
  description = "Tags for the VPC"
  type        = map(string)
  default = {
    "name" = "vpc"
  }
}

variable "igw_tags" {
  description = "Tags for the IGW"
  type        = map(string)
  default = {
    "name" = "igw"
  }
}

variable "environment" {
  type        = string
  description = "environment for vpc"
  default     = "dev"
}

variable "security_group" {
  type        = string
  description = "vpc security group "
  default     = "fun"
}

variable "public_subnet_mask" {
  type        = number
  description = "Subnet mask value for CIDR calculation"
  default     = 2
}

variable "private_subnet_mask" {
  type        = number
  description = "Subnet mask value for CIDR calculation"
  default     = 2
}

#LOAD BALANCER

variable "load_balancer_name" {
  description = "Name of the AWS Load Balancer"
  type        = string
  default     = "fun-lb"
}

variable "internal" {
  description = "Whether the load balancer is internal or external"
  type        = bool
  default     = false
}

variable "load_balancer_type" {
  description = "Type of the AWS Load Balancer (application or network)"
  type        = string
  default     = "application" # Change if using a different LB type
}

variable "lb_security_group" {
  description = "Security group name for the load balancer"
  type        = string
  default     = "fun-lsg"
}

variable "target_group_name" {
  description = "Name of the target group for the load balancer"
  type        = string
  default     = "fun-tg"
}

variable "dns_name" {
  description = "DNS name for the Route 53 record"
  type        = string
}

variable "zone_id" {
  description = "Route 53 hosted zone ID"
  type        = string
}


# EC2 

variable "backend_bucket" {
  description = "S3 bucket for Terraform state"
  default     = "fun-terraform-backend"
}

variable "ec2_key_name" {
  description = "EC2 key pair name"
  default     = "fun-ec2-key"
}

variable "ami" {
  description = "AMI ID for the EC2 instance"
  default     = "ami-0f403e3180720dd7e"
}

variable "ec2_instance_type" {
  description = "Instance type for the EC2 instance"
  default     = "t3.medium"
}


#variable "trusted_ip" {
#  description = "Trusted IP range for SSH access"
#  default = ["0.0.0.0/0"]
#}

variable "public_key_file" {
  description = "Optional public key file path"
  default     = null
}
