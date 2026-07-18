# Latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# VPC
resource "aws_vpc" "atlas_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = "project-atlas-vpc"
    Project = "Project-Atlas"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "atlas_igw" {
  vpc_id = aws_vpc.atlas_vpc.id

  tags = {
    Name    = "project-atlas-igw"
    Project = "Project-Atlas"
  }
}

# Public Subnet
resource "aws_subnet" "atlas_public_subnet" {
  vpc_id                  = aws_vpc.atlas_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "${var.aws_region}a"

  tags = {
    Name    = "project-atlas-public-subnet"
    Project = "Project-Atlas"
  }
}

# Public Route Table
resource "aws_route_table" "atlas_public_rt" {
  vpc_id = aws_vpc.atlas_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.atlas_igw.id
  }

  tags = {
    Name    = "project-atlas-public-route-table"
    Project = "Project-Atlas"
  }
}

# Associate Route Table with Subnet
resource "aws_route_table_association" "atlas_public_association" {
  subnet_id      = aws_subnet.atlas_public_subnet.id
  route_table_id = aws_route_table.atlas_public_rt.id
}

# Security Group
resource "aws_security_group" "atlas_sg" {
  name        = "project-atlas-sg"
  description = "Allow SSH and Project Atlas application traffic"
  vpc_id      = aws_vpc.atlas_vpc.id

  ingress {
    description = "Project Atlas application"
    from_port   = 5001
    to_port     = 5001
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "project-atlas-sg"
    Project = "Project-Atlas"
  }
}

# EC2 Instance
resource "aws_instance" "atlas_server" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.atlas_public_subnet.id
  vpc_security_group_ids      = [aws_security_group.atlas_sg.id]
  key_name                    = var.key_name
  associate_public_ip_address = true

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y docker
              systemctl enable docker
              systemctl start docker
              usermod -aG docker ec2-user
              EOF

  tags = {
    Name    = "project-atlas-server"
    Project = "Project-Atlas"
  }
}