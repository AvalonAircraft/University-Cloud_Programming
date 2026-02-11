variable "region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "cloud-ha"
}

variable "container_image" {
  type        = string
  default     = "nginx:latest"
  description = "Container image to deploy (e.g. nginx:latest, your-app:v1)"
}

variable "container_port" {
  type    = number
  default = 80
}

variable "cpu" {
  type        = number
  default     = 256
  description = "Fargate CPU units (256 = 0.25 vCPU)"
}

variable "memory" {
  type        = number
  default     = 512
  description = "Fargate memory in MiB"
}

variable "desired_count" {
  type        = number
  default     = 2
  description = "Initial number of ECS tasks (2 for High Availability)"
}

variable "min_capacity" {
  type        = number
  default     = 2
  description = "Minimum number of ECS tasks (Auto Scaling)"
}

variable "max_capacity" {
  type        = number
  default     = 10
  description = "Maximum number of ECS tasks (Auto Scaling)"
}

variable "cpu_target_value" {
  type        = number
  default     = 70
  description = "Target CPU utilization percentage for Auto Scaling"
}

variable "tags" {
  type = map(string)
  default = {
    Project     = "CloudArchitektur"
    Environment = "Demo"
    ManagedBy   = "Terraform"
  }
}
