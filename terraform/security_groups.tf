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
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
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
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "resource-security-group"
  }
}