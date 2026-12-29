output "name_servers" {
  description = "Enter these at the .np registry as primary/secondary server"
  value = aws_route53_zone.main.name_servers
}

output "zone_id" {
    description = "value"
    value = aws_route53_zone.main.zone_id
}

output "domain_name" {
  description = "The domain"
  value = aws_route53_zone.main.name
}