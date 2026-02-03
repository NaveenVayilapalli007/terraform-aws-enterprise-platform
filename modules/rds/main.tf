variable "subnets" {}
variable "security_group" {}
variable "tags" {}

resource "aws_db_subnet_group" "subnet-group" {
  name       = "rds-subnet-group"
  subnet_ids = var.subnets
  tags       = var.tags
}

resource "aws_db_instance" "this" {
  identifier              = "app-rds"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"

  username                = "admin"
  password                = "Password123!"   # 🔥 will fix later with Secrets Manager

  skip_final_snapshot     = true
  publicly_accessible     = false

  vpc_security_group_ids  = [var.security_group]
  db_subnet_group_name    = aws_db_subnet_group.subnet-group.name

  tags = var.tags
}
