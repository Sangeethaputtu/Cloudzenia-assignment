# terraform/modules/rds/main.tf
resource "random_password" "db_password" {
  length  = 16
  special = true
}

resource "aws_secretsmanager_secret" "db_creds" {
  name = "${var.project}-rds-creds"
}

resource "aws_secretsmanager_secret_version" "db_creds_version" {
  secret_id = aws_secretsmanager_secret.db_creds.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db_password.result
    engine   = var.engine
    dbname   = var.db_name
  })
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.project}-db-subnet-group"
  subnet_ids = var.private_subnets
}

resource "aws_db_instance" "this" {
  identifier = "${var.project}-db"
  engine = var.engine
  instance_class = var.instance_class
  name = var.db_name
  username = var.db_master_user
  password = random_password.db_password.result
  db_subnet_group_name = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.rds_sg_id]
  allocated_storage = 20
  multi_az = false
  backup_retention_period = var.backup_retention_days
  skip_final_snapshot = true
  publicly_accessible = false
  tags = { Name = "${var.project}-rds" }
}
