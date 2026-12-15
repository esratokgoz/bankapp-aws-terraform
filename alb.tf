# 🏨 The reception of our hotel: the Application Load Balancer (ALB).
# Guests (browsers) from the internet come here first.
resource "aws_alb" "bankapp" { # "aws_lb" is the newer name, same thing
  name = "bankapp-alb"         # name shown in the AWS console

  # internal = "only for inside?"
  # false = no, open to the internet (front-door reception)
  # Default is already false, but we write it so readers see it clearly.
  internal = false

  # The badge 🪪 of the reception: our alb SG opens doors 80 and 443 to everyone.
  security_groups = [aws_security_group.alb.id]

  # Where the reception stands: in BOTH public subnets (2 AZs).
  # If one AZ goes down, the other keeps working. AWS needs at least 2.
  subnets = [aws_subnet.public_a.id, aws_subnet.public_b.id]

  tags = {
    Name = "bankapp-alb"
  }
}

resource "aws_lb_target_group" "stage" {

  name     = "bankapp-target-group-stage"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.bankapp.id

  health_check {
    path = "/actuator/health"
  }
}

resource "aws_lb_target_group" "prod" {

  name     = "bankapp-target-group-prod"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.bankapp.id

  health_check {
    path = "/actuator/health"
  }
}

resource "aws_lb_target_group_attachment" "stage" {
  target_group_arn = aws_lb_target_group.stage.arn
  target_id        = aws_instance.docker-host-stage.id
  port             = 8080
}

resource "aws_lb_target_group_attachment" "prod" {
  target_group_arn = aws_lb_target_group.prod.arn
  target_id        = aws_instance.docker-host-prod.id
  port             = 8080
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_alb.bankapp.arn
  port              = 443
  protocol          = "HTTPS"

  ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn = aws_acm_certificate_validation.bankapp.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.prod.arn
  }

}

# Stage rule: testers who type stage.esra-capstone.xyz go to the stage list.
# Everyone else follows the listener's default → prod.
resource "aws_lb_listener_rule" "stage" {
  listener_arn = aws_lb_listener.https.arn # attach to the 443 door
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.stage.arn # WHERE: stage list
  }

  condition {
    host_header {
      values = ["stage.esra-capstone.xyz"] # WHO: visitors who typed this name
    }
  }
}

# Door 80: nobody gets in here, everyone is redirected to the HTTPS door 443.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_alb.bankapp.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301" # 301 = "moved permanently"
    }
  }
}