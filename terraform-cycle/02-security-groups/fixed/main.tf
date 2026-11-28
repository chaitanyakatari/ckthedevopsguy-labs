resource "aws_security_group" "web" {
  name   = "orders-web"
  vpc_id = "vpc-0a1b2c3d4e5f60718"
}

resource "aws_security_group" "db" {
  name   = "orders-db"
  vpc_id = "vpc-0a1b2c3d4e5f60718"
}
