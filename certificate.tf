data "aws_route53_zone" "bankapp" {
  name = "esra-capstone.xyz"
}
resource "aws_acm_certificate" "bankapp" {
  domain_name               = "esra-capstone.xyz"
  subject_alternative_names = ["*.esra-capstone.xyz"]
  validation_method         = "DNS"

  tags = {
    Name = "bankapp-certificate"
  }
}

resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.bankapp.domain_validation_options :
    dvo.domain_name => dvo
  }

  zone_id         = data.aws_route53_zone.bankapp.zone_id
  name            = each.value.resource_record_name
  type            = each.value.resource_record_type
  records         = [each.value.resource_record_value]
  ttl             = 60
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "bankapp" {
  certificate_arn         = aws_acm_certificate.bankapp.arn
  validation_record_fqdns = [for record in aws_route53_record.cert_validation : record.fqdn]
}