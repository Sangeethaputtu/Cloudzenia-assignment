variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-2" # Hyderabad
}

variable "project" {
  description = "Project identifier prefix"
  type        = string
  default     = "cloudzenia"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "Public subnet CIDRs"
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnets" {
  description = "Private subnet CIDRs"
  type        = list(string)
  default     = ["10.0.2.0/24", "10.0.3.0/24"]
}

variable "domain_name" {
  description = "Your domain for Route53 (optional)"
  type        = string
  default     = ""
}

variable "key_pair_name" {
  description = "EC2 Key Pair Name"
  type        = string
  default     = "cloudzenia-key"
}
