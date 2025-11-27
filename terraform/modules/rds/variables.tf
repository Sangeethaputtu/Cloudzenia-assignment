variable "project" {}
variable "private_subnets" { type = list(string) }
variable "engine" { default = "mysql" }
variable "instance_class" { default = "db.t3.micro" } # free tier eligible maybe
variable "db_name" { default = "wordpress" }
variable "db_master_user" { default = "masteruser" }
variable "db_username" { default = "wpuser" }
variable "backup_retention_days" { default = 7 }
variable "rds_sg_id" {}
