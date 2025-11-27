output "instance_id" { value = aws_instance.app.id }
output "public_ip" { value = aws_eip.app_eip[0].public_ip if length(aws_eip.app_eip) > 0 else aws_instance.app.public_ip }
