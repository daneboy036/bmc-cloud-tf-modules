output "alb_dns_name" {
  value = aws_alb.alb.dns_name
}

output "alb_fqdn" {
  value = "http://${aws_alb.alb.dns_name}"
}
