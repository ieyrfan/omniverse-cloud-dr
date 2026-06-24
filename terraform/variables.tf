variable "aws_region" {
  description = "The primary AWS region"
  default     = "us-east-1"
}

variable "aws_dr_region" {
  description = "The secondary AWS region for Disaster Recovery"
  default     = "us-west-2"
}

variable "environment" {
  description = "Environment name"
  default     = "portfolio-prod"
}

variable "instance_type" {
  description = "EC2 instance type"
  default     = "t2.micro"
}

variable "openai_api_key" {
  description = "API Key for AI Alerts (OpenAI) - For portfolio demonstration"
  type        = string
  sensitive   = true
  default     = "sk-dummy-key"
}
