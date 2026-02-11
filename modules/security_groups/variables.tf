variable "vpc_id" {
  description = "ID of the VPC where security groups will be created"
  type        = string
}

variable "name" {
  description = "Name prefix for security group resources"
  type        = string
  default     = "university"
}

variable "container_port" {
  description = "Port the ECS container listens on"
  type        = number
  default     = 80
}

variable "tags" {
  description = "Tags to apply to all security group resources"
  type        = map(string)
  default     = {}
}
