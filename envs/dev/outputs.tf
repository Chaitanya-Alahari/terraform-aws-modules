output "alb_dns_name" {
  description = "Open this URL in a browser after apply"
  value       = module.web.alb_dns_name
}

output "vpc_id" {
  value = module.vpc.vpc_id
}
