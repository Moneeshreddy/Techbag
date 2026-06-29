data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = var.vpc_tags
}

resource "aws_subnet" "public" {
  count                   = length(var.azs)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, var.public_subnet_mask, count.index)
  availability_zone       = element(data.aws_availability_zones.available.names, count.index)
  map_public_ip_on_launch = true

  tags = merge(var.vpc_tags, {
    "Name" = "${var.environment}-public_subnet-${count.index + 1}-${element(data.aws_availability_zones.available.names, count.index)}"
  })
}

resource "aws_subnet" "private" {
  count             = length(var.azs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, var.private_subnet_mask, count.index + length(var.azs))
  availability_zone = element(data.aws_availability_zones.available.names, count.index)

  tags = merge(var.vpc_tags, {
    "Name" = "${var.environment}-private_subnet-${count.index + 1}-${element(data.aws_availability_zones.available.names, count.index)}"
  })
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags   = var.igw_tags
}

resource "aws_nat_gateway" "nat" {
  count         = length(var.azs)
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id
  tags = {
    "Name" = "${var.environment}-nat-gateway-${count.index + 1}-${element(var.azs, count.index)}"
  }
}

resource "aws_eip" "nat" {
  count = length(var.azs)
  vpc   = true
  tags = {
    "Name" = "${var.environment}-nat-gateway-ip-${count.index + 1}-${element(var.azs, count.index)}"
  }
}

resource "aws_default_route_table" "default" {
  default_route_table_id = aws_vpc.main.default_route_table_id
  tags = {
    Name = "public-route-table"
  }
}

resource "aws_route" "public_internet_gateway" {
  route_table_id         = aws_default_route_table.default.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public_subnet_assoc" {
  count          = length(var.azs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_default_route_table.default.id
}

resource "aws_route_table" "private" {
  count  = length(var.azs)
  vpc_id = aws_vpc.main.id

  tags = merge(var.vpc_tags, {
    "Name"        = "private-rt-${count.index + 1}-${element(var.azs, count.index)}",
    "Environment" = var.environment
  })
}

resource "aws_route" "private_subnet_route" {
  count                  = length(var.azs)
  route_table_id         = aws_route_table.private[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat[count.index].id
}

resource "aws_route_table_association" "private_subnet_assoc" {
  count          = length(var.azs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}


# Load Balancer
resource "aws_lb" "load_balancer" {
  name                       = var.load_balancer_name
  internal                   = false
  load_balancer_type         = "application"
  enable_deletion_protection = false
  security_groups            = [aws_security_group.lb_sg.id]
  subnets                    = tolist(aws_subnet.public[*].id)

  tags = {
    Name        = "LoadBalancer"
    Environment = var.environment
  }
}

# Security Group for Load Balancer
resource "aws_security_group" "lb_sg" {
  vpc_id      = aws_vpc.main.id
  name        = "LoadBalancer-SG"
  description = "Security group for the Load Balancer"

  # Allow HTTP traffic on port 80
  ingress {
    description = "Allow HTTP traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow traffic from anywhere
  }

  # Allow traffic from the private subnets to the endpoint
  ingress {
    description = "Allow private subnet access"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = aws_subnet.private[*].cidr_block
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow traffic on port 8501 (for example, for a web app or custom service) from a trusted IP range
  ingress {
    from_port   = 8501
    to_port     = 8501
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with trusted IP range or CIDR block
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "LoadBalancer Security Group"
  }
}

# Target Group
resource "aws_lb_target_group" "tg" {
  name     = var.target_group_name
  port     = 8501 # Target EC2 instance running on port 8501
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path     = "/"
    protocol = "HTTP"
  }

  tags = {
    Name = "AppTargetGroup"
  }
}

# HTTP Listener (Port 80)
resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_lb.load_balancer.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}

# Route53 Record for DNS Mapping
resource "aws_route53_record" "app_dns" {
  zone_id = var.zone_id
  name    = var.dns_name
  type    = "A"
  alias {
    name                   = aws_lb.load_balancer.dns_name
    zone_id                = aws_lb.load_balancer.zone_id
    evaluate_target_health = true
  }
}

# Attach Target Group to EC2 Instance
resource "aws_lb_target_group_attachment" "app_tg_attachment" {
  target_group_arn = aws_lb_target_group.tg.arn
  target_id        = aws_instance.master.id
  port             = 8501
}


# EC2 INSATNCE

resource "tls_private_key" "ssh_server" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "aws_key_pair" "main" {
  key_name = var.ec2_key_name
  #  public_key = var.public_key_file != null ? file(var.public_key_file) : tls_private_key.ssh_server.public_key_openssh
  public_key = tls_private_key.ssh_server.public_key_openssh
}

resource "aws_iam_role" "ec2_iam_role" {
  name = "ec2-${var.environment}-iam-role"
  path = "/"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "ec2_ssm_policy_attachment" {
  role       = aws_iam_role.ec2_iam_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "ec2_logging_policy_attachment" {
  role       = aws_iam_role.ec2_iam_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_role_policy_attachment" "ec2_security_policy_attachment" {
  role       = aws_iam_role.ec2_iam_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
}

resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "ec2-${var.environment}-ip"
  role = aws_iam_role.ec2_iam_role.name
}

# Elastic IP for EC2
resource "aws_eip" "master" {
  vpc = true
}

resource "aws_eip_association" "master" {
  allocation_id = aws_eip.master.id
  instance_id   = aws_instance.master.id
}

# EC2 instance definition
resource "aws_instance" "master" {
  ami                  = var.ami # Make sure this is a production-ready AMI
  instance_type        = var.ec2_instance_type
  key_name             = aws_key_pair.main.key_name
  subnet_id            = aws_subnet.public[0].id
  user_data            = file("${path.module}/base-setup.sh") # Your EC2 startup script
  security_groups      = [aws_security_group.lb_sg.id]
  iam_instance_profile = aws_iam_instance_profile.ec2_instance_profile.name

  root_block_device {
    volume_size = 50
    volume_type = "gp3"
  }
  tags = {
    Name        = "fun-server"
    Environment = var.environment
  }

}

# 30 GB EBS volume with gp3 type
resource "aws_ebs_volume" "master_volume" {
  availability_zone = aws_instance.master.availability_zone # Matches the AZ of your EC2 instance
  size              = 50                                    # Size in GB
  type              = "gp3"                                 # General Purpose SSD (gp3)

  tags = {
    Name        = "fun-server-volume"
    Environment = var.environment
  }
}

# Attach the volume to the EC2 instance
resource "aws_volume_attachment" "ebs_attachment" {
  device_name = "/dev/sdf" # Device name on the EC2 instance (can be /dev/sdf or any other free device)
  volume_id   = aws_ebs_volume.master_volume.id
  instance_id = aws_instance.master.id

}

resource "local_file" "ssh_key" {
  filename = "${aws_key_pair.main.key_name}.pem"
  content  = tls_private_key.ssh_server.private_key_pem
}