resource "aws_security_group" "web" {
  name   = "orders-web"
  vpc_id = "vpc-0a1b2c3d4e5f60718"

  egress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.db.id]
  }
}

resource "aws_security_group" "db" {
  name   = "orders-db"
  vpc_id = "vpc-0a1b2c3d4e5f60718"

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }
}
