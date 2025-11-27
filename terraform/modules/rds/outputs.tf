output "rds_endpoint" { value = aws_db_instance.this.address }
output "rds_secret_arn" { value = aws_secretsmanager_secret.db_creds.arn }
