output "cluster_arn" {
  value = aws_ecs_cluster.main.arn
}

output "ecr_repo_url" {
  value = aws_ecr_repository.microservice.repository_url
}
