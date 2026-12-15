# Phone-book entries 📒: names → the ALB (alias = point to it by name, not by IP)

# Prod: esra-capstone.xyz → ALB (the listener's default sends it to prod)
resource "aws_route53_record" "prod" {
  zone_id = data.aws_route53_zone.bankapp.zone_id
  name    = "esra-capstone.xyz"
  type    = "A"

  alias {
    name                   = aws_alb.bankapp.dns_name
    zone_id                = aws_alb.bankapp.zone_id
    evaluate_target_health = true
  }
}

# Stage: stage.esra-capstone.xyz → same ALB (the stage rule sends it to stage)
resource "aws_route53_record" "stage" {
  zone_id = data.aws_route53_zone.bankapp.zone_id
  name    = "stage.esra-capstone.xyz"
  type    = "A"

  alias {
    name                   = aws_alb.bankapp.dns_name
    zone_id                = aws_alb.bankapp.zone_id
    evaluate_target_health = true
  }
}