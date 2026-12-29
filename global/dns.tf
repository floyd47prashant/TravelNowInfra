#we can create subdomain zones for dev, prod etc, but since
#we'll use the single domain for dev prod - we'll only write one resource

resource "aws_route53_zone" "main" {
  name = var.domain_name
  comment = "Public DNS for ${var.project} (managed by Terraform)"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_route53_record" "caa_record" {
  zone_id = aws_route53_zone.main.id
  name = var.domain_name
  ttl = "3600"
  type = "CAA"
  records = [
    #fmt => 0-non-critical flag, 
    #issue-grants permission to issue standard single-name certificates
    #"amazon.com"- Identifies Amazon's CA as the only permitted issuer
    "0 issue \"amazon.com\"",
    "0 issuewild \"amazon.com\""
  ]
}
