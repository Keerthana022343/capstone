# IAM trust policy for ECS Fargate tasks

data "aws_iam_policy_document" "ecs_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}


# ECS execution role

resource "aws_iam_role" "ecs_execution" {
  name               = "shopnest-ecs-execution-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
}


# Allow ECS to pull ECR images and write CloudWatch logs

resource "aws_iam_role_policy_attachment" "ecs_execution" {
  role = aws_iam_role.ecs_execution.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}


# ECS application task role

resource "aws_iam_role" "ecs_task" {
  name               = "shopnest-ecs-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
}


# Allow ShopNest to read only its signing key

resource "aws_iam_role_policy" "shopnest_secret_access" {
  name = "shopnest-secret-read-policy"

  role = aws_iam_role.ecs_task.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ReadSigningKey"
        Effect = "Allow"

        Action = [
          "s3:GetObject"
        ]

        Resource = "${aws_s3_bucket.shopnest_secrets.arn}/secrets/signing.key"
      },
      {
        Sid    = "DecryptSigningKey"
        Effect = "Allow"

        Action = [
          "kms:Decrypt"
        ]

        Resource = aws_kms_key.shopnest.arn

        Condition = {
          StringEquals = {
            "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
          }
        }
      }
    ]
  })
}
