output "cloudfront_url" {
  description = "CloudFront HTTPS URL (global low-latency access point)"
  value       = "https://${module.cloudfront.cloudfront_domain_name}"
}

output "alb_dns_name" {
  description = "ALB DNS name (not directly accessible - only via CloudFront)"
  value       = module.alb.alb_dns_name
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "ecs_cluster_arn" {
  description = "ECS Cluster ARN"
  value       = module.ecs.cluster_arn
}

output "ecs_service_name" {
  description = "ECS Service Name"
  value       = module.ecs.service_name
}

output "cloudfront_distribution_id" {
  description = "CloudFront Distribution ID"
  value       = module.cloudfront.cloudfront_distribution_id
}
