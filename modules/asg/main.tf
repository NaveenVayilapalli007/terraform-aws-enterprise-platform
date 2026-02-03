variable "subnets" {}
variable "alb_target_group" {}
variable "instance_sg" {}
variable "iam_instance_role" {}
variable "tags" {}

resource "aws_launch_template" "template" {
  image_id      = "ami-0f5ee92e2d63afc18"
  instance_type = "t3.micro"

  iam_instance_profile {
    name = var.iam_instance_role
  }

  network_interfaces {
    security_groups = [var.instance_sg]
  }

  tags = var.tags
}

resource "aws_autoscaling_group" "asg" {
  min_size            = 1
  max_size            = 3
  desired_capacity    = 1
  vpc_zone_identifier = var.subnets
  target_group_arns  = [var.alb_target_group]

  launch_template {
    id      = aws_launch_template.template.id
    version = "$Latest"
  }

  dynamic "tag" {
    for_each = merge(
      var.tags,
      {
        Name = "app-asg"
      }
    )

    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }
}
