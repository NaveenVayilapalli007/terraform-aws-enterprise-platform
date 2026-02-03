resource "aws_iam_role" "ec2" {
  name = "ec2-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_instance_profile" "iprofile" {
  role = aws_iam_role.ec2.name
}

output "ec2_role" {
  value = aws_iam_instance_profile.iprofile.name
}
