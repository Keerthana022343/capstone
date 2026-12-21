# ECS Fargate cluster

resource "aws_ecs_cluster" "shopnest" {
  name = "shopnest-cluster"

  tags = {
    Name = "shopnest-cluster"
  }
}


# CloudWatch log group

resource "aws_cloudwatch_log_group" "shopnest" {
  name              = "/ecs/shopnest"
  retention_in_days = 7
}


# ECS Fargate task definition

resource "aws_ecs_task_definition" "shopnest" {
  family                   = "shopnest-task"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"

  cpu    = "256"
  memory = "512"

  execution_role_arn = aws_iam_role.ecs_execution.arn
  task_role_arn      = aws_iam_role.ecs_task.arn

  container_definitions = jsonencode([
    {
      name      = "shopnest"
      image     = "457553344094.dkr.ecr.eu-north-1.amazonaws.com/shopnest@sha256:a7c1a7fd16e6a97933379abd4f7c6469232f19f36206c09e719fc8d452976f14"
      essential = true

      portMappings = [
        {
          containerPort = 8000
          hostPort      = 8000
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "SIGNING_KEY_SOURCE"
          value = "s3://cap01-shopnest-secrets-457553344094/secrets/signing.key"
        },
        {
          name  = "LOG_FORMAT"
          value = "json"
        },
        {
          name  = "PORT"
          value = "8000"
        },
        {
          name  = "AWS_REGION"
          value = "eu-north-1"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          awslogs-group         = aws_cloudwatch_log_group.shopnest.name
          awslogs-region        = "eu-north-1"
          awslogs-stream-prefix = "ecs"
        }
      }
    }
  ])

  tags = {
    Name = "shopnest-task"
  }

  depends_on = [
    aws_iam_role_policy_attachment.ecs_execution,
    aws_iam_role_policy.shopnest_secret_access
  ]
}

resource "aws_ecs_service" "shopnest" {
  name    = "shopnest-service"
  cluster = aws_ecs_cluster.shopnest.id

  task_definition = aws_ecs_task_definition.shopnest.arn

  desired_count = 2
  launch_type   = "FARGATE"

  network_configuration {
    subnets = aws_subnet.private[*].id

    security_groups = [
      aws_security_group.ecs.id
    ]

    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.shopnest.arn
    container_name   = "shopnest"
    container_port   = 8000
  }

  health_check_grace_period_seconds = 60

  depends_on = [
    aws_lb_listener.http
  ]
}
