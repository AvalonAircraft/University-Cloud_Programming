# 1) VPC - Multi-AZ Networking
module "vpc" {
  source = "../../modules/vpc"
  name   = var.project_name
  tags   = var.tags
}

# 2) Security Groups
module "security_groups" {
  source         = "../../modules/security_groups"
  vpc_id         = module.vpc.vpc_id
  name           = var.project_name
  container_port = var.container_port
  tags           = var.tags
}

# 3) Application Load Balancer (High Availability)
module "alb" {
  source            = "../../modules/alb"
  name              = "${var.project_name}-alb"
  vpc_id            = module.vpc.vpc_id
  subnet_ids        = module.vpc.public_subnet_ids
  security_group_id = module.security_groups.alb_security_group_id
  container_port    = var.container_port
  tags              = var.tags
}

# 4) ECS Fargate (Auto-Scaling Container Platform)
module "ecs" {
  source            = "../../modules/ecs"
  cluster_name      = "${var.project_name}-cluster"
  service_name      = "${var.project_name}-service"
  task_family       = "${var.project_name}-task"
  container_name    = var.project_name
  container_image   = var.container_image
  container_port    = var.container_port
  cpu               = var.cpu
  memory            = var.memory
  desired_count     = var.desired_count
  min_capacity      = var.min_capacity
  max_capacity      = var.max_capacity
  cpu_target_value  = var.cpu_target_value
  subnet_ids        = module.vpc.private_subnet_ids
  security_group_id = module.security_groups.ecs_security_group_id
  target_group_arn  = module.alb.target_group_arn
  log_group_name    = "/ecs/${var.project_name}"
  tags              = var.tags
}

# 5) CloudFront CDN (Global Low-Latency)
module "cloudfront" {
  source       = "../../modules/cloudfront"
  alb_dns_name = module.alb.alb_dns_name
  tags         = var.tags
}
