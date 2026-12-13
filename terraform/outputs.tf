# Public IP of the Bastion Host
output "bastion_public_ip" {
  description = "Public IPv4 address of the Bastion Host"
  value       = aws_instance.bastion.public_ip
}

# Private IP of the Bastion Host
output "bastion_private_ip" {
  description = "Private IPv4 address of the Bastion Host"
  value       = aws_instance.bastion.private_ip
}

# Private IP of the Resource EC2
output "resource_private_ip" {
  description = "Private IPv4 address of the Resource EC2"
  value       = aws_instance.resource.private_ip
}

# VPC ID
output "vpc_id" {
  description = "ID of the assessment VPC"
  value       = aws_vpc.assessment.id
}