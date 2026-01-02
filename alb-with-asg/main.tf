resource "aws_alb" "alb" {
  name               = var.name
  internal           = false
  load_balancer_type = "application"
  security_groups    = var.security_group_ids
  subnets            = var.subnet_ids

  tags = {
    Name = var.tag_name
  }
}

resource "aws_lb_target_group" "http_target_group" {
  name     = "${var.name}-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200-399" # http codes to check for
    interval            = 30        # seconds between health checks
    timeout             = 5         # time in seconds that no response means failed health check
    healthy_threshold   = 2         # number of required successes to be healthy
    unhealthy_threshold = 2
  }

  tags = {
    Name = "${var.tag_name}-tg"
  }
}

resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_alb.alb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.http_target_group.arn
  }
}

resource "aws_autoscaling_attachment" "asg_attachment" {
  autoscaling_group_name = var.asg_id
  lb_target_group_arn    = aws_lb_target_group.http_target_group.arn
}
