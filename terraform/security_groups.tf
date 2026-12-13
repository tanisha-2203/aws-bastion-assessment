# Security Group for the Bastion Host
resource "aws_security_group" "bastion" {
  name        = "bastion-security-group"
  description = "Allow SSH only from administrator public IP"
  vpc_id      = aws_vpc.assessment.id

  ingress {
    description = "SSH access from trusted public IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  egress {
    description = "SSH access to private subnet"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [aws_subnet.private.cidr_block]
  }

  egress {
    description = "HTTP for package updates"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTPS for package updates"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "bastion-security-group"
  }
}

# Security Group for the Private Resource EC2
resource "aws_security_group" "resource" {
  name        = "resource-security-group"
  description = "Allow SSH only from the Bastion Host"
  vpc_id      = aws_vpc.assessment.id

  ingress {
    description     = "SSH access only from Bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  egress {
    description = "Allow outbound traffic within VPC"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [aws_vpc.assessment.cidr_block]
  }

  tags = {
    Name = "resource-security-group"
  }
}