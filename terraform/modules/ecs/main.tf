# -------------------------
# ECR Repository
# -------------------------
resource "aws_ecr_repository" "microservice" {
  name = "${var.project}-microservice"
}

# -------------------------
# ECS Cluster
# -------------------------
resource "aws_ecs_cluster" "main" {
  name = "${var.project}-cluster"
}

# -------------------------
# IAM Role for ECS Task Execution
# -------------------------
resource "aws_iam_role" "ecs_task_exec" {
  name = "${var.project}-ecs-task-exec-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "sts:AssumeRole"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_exec_attach" {
  role       = aws_iam_role.ecs_task_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# -------------------------
# Task Definition
# -------------------------
resource "aws_ecs_task_definition" "microservice" {
  family                   = "${var.project}-microservice"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_exec.arn

  container_definitions = jsonencode([
    {
      name      = "microservice"
      image     = "${aws_ecr_repository.microservice.repository_url}:latest"
      essential = true
      portMappings = [{
        containerPort = 80
        hostPort      = 80
      }]
    }
  ])
}

# -------------------------
# ECS Service
# -------------------------
resource "aws_ecs_service" "microservice" {
  name            = "${var.project}-microservice-svc"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.microservice.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = var.private_subnets
    security_groups = [var.app_sg_id]
  }

  load_balancer {
    target_group_arn = var.alb_tg_arn
    container_name   = "microservice"
    container_port   = 80
  }

  depends_on = [var.alb_tg_arn]
}
