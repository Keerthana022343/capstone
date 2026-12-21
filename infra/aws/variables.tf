variable "aws_region" {
  description = "AWS region for ShopNest"
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "shopnest"
}

variable "container_port" {
  description = "ShopNest application port"
  type        = number
  default     = 8000
}

variable "allowed_cidr" {
  description = "Approved public IP address"
  type        = string
  default     = "35.154.195.33/32"
}

variable "alert_email" {
  description = "Email address for SNS alerts"
  type        = string
  default     = "k22290811@gmail.com"
}

variable "expiry" {
  description = "Resource expiry tag"
  type        = string
  default     = "2027-01-31"
}

