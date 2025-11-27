################################################################################
# VPC module (you already have this)
################################################################################
module "vpc" {
  source          = "./modules/vpc"
  project         = var.project
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
  azs             = ["ap-south-2a", "ap-south-2b"]
}

################################################################################
# Security groups
################################################################################
module "security" {
  source            = "./modules/security"
  project           = var.project
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  allowed_ssh_cidr  = "163.116.214.48/32" # replace with your IP if you want SSH access, or keep 0.0.0.0/0 (not secure)
}

################################################################################
# ALB
################################################################################
module "alb" {
  source            = "./modules/alb"
  project           = var.project
  public_subnet_ids = module.vpc.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
  vpc_id            = module.vpc.vpc_id
}

################################################################################
# Useful outputs
################################################################################
output "alb_dns_name" {
  value = module.alb.alb_dns
}

output "alb_arn" {
  value = module.alb.alb_arn
}

output "app_sg_id" {
  value = module.security.app_sg_id
}
# -------------------------
# Test EC2 instance (single)
# -------------------------
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical official

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}


resource "aws_instance" "test_app" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  subnet_id                   = module.vpc.public_subnet_ids[0]
  key_name                    = var.key_pair_name
  vpc_security_group_ids      = [module.security.app_sg_id]
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y docker.io nginx
    systemctl enable --now docker
    docker run -d --name namaste -p 8080:80 --restart unless-stopped nginx:stable
    docker exec namaste bash -lc "echo 'Namaste from Container' > /usr/share/nginx/html/index.html"
    cat > /etc/nginx/sites-available/default <<'NGINX'
    server {
      listen 80;
      server_name _;
      location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
      }
    }
    NGINX
    systemctl restart nginx
  EOF

  tags = {
    Name = "${var.project}-test-app"
  }
}

# allocate an Elastic IP for convenience (optional but useful for SSH)
resource "aws_eip" "test_app_eip" {
  instance = aws_instance.test_app.id
  # vpc        = true
  depends_on = [aws_instance.test_app]
}

# register EC2 instance in ALB target group (target_type = "instance")
resource "aws_lb_target_group_attachment" "test_attach" {
  target_group_arn = module.alb.tg_arn
  target_id        = aws_instance.test_app.id
  port             = 80
  depends_on       = [aws_instance.test_app]
}

output "test_instance_id" {
  value = aws_instance.test_app.id
}
output "test_instance_public_ip" {
  value = aws_eip.test_app_eip.public_ip
}

################################################################################
# ECS (FARGATE) + ECR + Microservice
################################################################################
module "ecs" {
  source          = "./modules/ecs"
  project         = var.project
  vpc_id          = module.vpc.vpc_id
  private_subnets = module.vpc.private_subnet_ids
  app_sg_id       = module.security.app_sg_id
  alb_tg_arn      = module.alb.ecs_tg_arn
}

# ------------------------------
# NAT gateway for private subnets
# ------------------------------
# Elastic IP for NAT
resource "aws_eip" "nat" {
  vpc = true
  tags = { Name = "${var.project}-nat-eip" }
}

# Use the first public subnet to host the NAT gateway
resource "aws_nat_gateway" "this" {
  allocation_id = aws_eip.nat.id
  subnet_id     = module.vpc.public_subnet_ids[0]
  tags = { Name = "${var.project}-natgw" }
}

# Route table for private subnets -> NAT
resource "aws_route_table" "private" {
  vpc_id = module.vpc.vpc_id
  tags = { Name = "${var.project}-private-rt" }
}

# Route 0.0.0.0/0 -> NAT
resource "aws_route" "private_default" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this.id
}

# Associate the private subnets to the new private route table
resource "aws_route_table_association" "private_assoc" {
  for_each     = toset(module.vpc.private_subnet_ids)
  subnet_id    = each.key
  route_table_id = aws_route_table.private.id
}
