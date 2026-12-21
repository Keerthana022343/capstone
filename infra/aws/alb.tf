# ShopNest Application Load Balancer

resource "aws_lb" "shopnest" {
  name               = "shopnest-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.alb.id
  ]

  subnets = aws_subnet.public[*].id

  enable_deletion_protection = false

  tags = {
    Name = "shopnest-alb"
  }
}


# Target group for ECS Fargate

resource "aws_lb_target_group" "shopnest" {
  name        = "shopnest-tg"
  port        = 8000
  protocol    = "HTTP"
  target_type = "ip"

  vpc_id = aws_vpc.shopnest.id

  health_check {
    enabled  = true
    path     = "/health"
    protocol = "HTTP"
    matcher  = "200"

    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "shopnest-target-group"
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.shopnest.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.shopnest.arn
  }
}
