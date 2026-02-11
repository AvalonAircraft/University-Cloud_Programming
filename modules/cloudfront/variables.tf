# modules/cloudfront/variables.tf

variable "alb_dns_name" {
  description = "DNS name of the ALB origin."
  type        = string
}

variable "price_class" {
  description = "CloudFront price class. PriceClass_100 covers US and Europe (cheapest)."
  type        = string
  default     = "PriceClass_100"
}

variable "tags" {
  description = "Tags to apply to the CloudFront distribution."
  type        = map(string)
  default     = {}
}
