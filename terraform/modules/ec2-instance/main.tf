resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  key_name               = var.key_name
  vpc_security_group_ids = [var.app_sg_id]
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y docker.io nginx
    systemctl enable --now docker
    docker run -d --name namaste -p 8080:80 --restart unless-stopped nginx:stable
    docker exec namaste bash -lc "echo 'Namaste from Container' > /usr/share/nginx/html/index.html"
    # configure host nginx to reverse proxy to container (optional)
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
    Name = "${var.project}-app-instance"
  }
}

# attach EIP if requested
resource "aws_eip" "app_eip" {
  count = var.assign_eip ? 1 : 0
  instance = aws_instance.app.id
  vpc = true
  tags = { Name = "${var.project}-eip" }
}

# Register instance with ALB target group (target_type = "instance" in your TG)
resource "aws_lb_target_group_attachment" "app_attach" {
  target_group_arn = var.alb_tg_arn
  target_id        = aws_instance.app.id
  port             = 80  # ALB will talk to nginx host port 80 (host nginx proxies to container)
}
