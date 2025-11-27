output "alb_arn" { value = aws_lb.this.arn }
output "alb_dns" { value = aws_lb.this.dns_name }
output "tg_arn" { value = aws_lb_target_group.default.arn }   # old EC2 TG
output "ecs_tg_arn" { value = aws_lb_target_group.ecs_tg.arn } # new ECS TG
