# Dedicated VPC for the Bastion Host assessment
resource "aws_vpc" "assessment" {
  cidr_block           = "10.10.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "assessment-vpc"
  }
}

# Public subnet for the Bastion Host
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.assessment.id
  cidr_block              = "10.10.1.0/24"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "bastion-public-subnet"
  }
}

# Private subnet for the Resource EC2 instance
resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.assessment.id
  cidr_block              = "10.10.2.0/24"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = false

  tags = {
    Name = "resource-private-subnet"
  }
}

# Internet Gateway attached to our VPC
resource "aws_internet_gateway" "assessment" {
  vpc_id = aws_vpc.assessment.id

  tags = {
    Name = "assessment-igw"
  }
}

# Public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.assessment.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.assessment.id
  }

  tags = {
    Name = "public-route-table"
  }
}

# Associate public subnet with public route table
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Private route table
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.assessment.id

  tags = {
    Name = "private-route-table"
  }
}

# Associate private subnet with private route table
resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}
