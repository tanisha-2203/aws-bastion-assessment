resource "aws_key_pair" "assessment" {
  key_name   = "aws-bastion-assessment"
  public_key = file(pathexpand("~/.ssh/aws-bastion-assessment.pub"))

  tags = {
    Name = "aws-bastion-assessment-key"
  }
}