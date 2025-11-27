# envs/prod/alb.tf
resource "aws_lb" "alb" {
  name               = "${var.project}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = module.vpc.public_subnets
}

resource "aws_lb_target_group" "wordpress_tg" {
  name     = "${var.project}-wp-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = module.vpc.vpc_id
  health_check { path = "/" }
}

resource "aws_lb_target_group" "micro_tg" {
  name = "${var.project}-micro-tg"
  port = 80
  protocol = "HTTP"
  vpc_id = module.vpc.vpc_id
  health_check { path = "/health" }
}

# HTTP listener redirect to HTTPS
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port = 80
  protocol = "HTTP"
  default_action {
    type = "redirect"
    redirect {
      port = "443"
      protocol = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}
