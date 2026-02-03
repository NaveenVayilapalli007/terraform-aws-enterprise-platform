variable "vpc_id" {}
variable "subnets" {}
variable "security_group" {}
variable "tags" {}

resource "aws_lb" "lb" {
  name               = "app-alb"
  load_balancer_type = "application"
  subnets            = var.subnets
  security_groups    = [var.security_group]
  tags               = var.tags
}

resource "aws_lb_target_group" "target_group" {
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  tags     = var.tags
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.lb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.target_group.arn
  }
}

output "target_group_arn" {
  value = aws_lb_target_group.target_group.arn
}
