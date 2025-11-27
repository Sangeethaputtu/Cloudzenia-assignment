variable "project" { type = string }
variable "ami_id" { type = string }           # provide ubuntu ami via data source in root or pass value
variable "instance_type" { type = string default = "t3.micro" }
variable "subnet_id" { type = string }
variable "key_name" { type = string }
variable "app_sg_id" { type = string }       # security group that allows ALB -> instance
variable "alb_tg_arn" { type = string }      # ALB target group ARN
variable "assign_eip" { type = bool default = true }
