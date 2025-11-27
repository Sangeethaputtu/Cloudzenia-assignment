variable "project" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "allowed_ssh_cidr" {
  type    = string
  default = "0.0.0.0/0" # change to your IP/CIDR for security
}
