resource "aws_iam_role" "deployer" {
  name = "orders-deployer"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { AWS = "arn:aws:iam::111122223333:root" }
    }]
  })
}

output "deployer_role_arn" {
  value = aws_iam_role.deployer.arn
}
