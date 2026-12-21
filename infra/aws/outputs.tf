output "ecr_repository_url" {
  description = "Amazon ECR repository URL"
  value       = aws_ecr_repository.shopnest.repository_url
}

output "ecr_repository_arn" {
  description = "Amazon ECR repository ARN"
  value       = aws_ecr_repository.shopnest.arn
}

output "aws_region" {
  description = "AWS deployment region"
  value       = var.aws_region
}

output "shopnest_secret_bucket" {
  value = aws_s3_bucket.shopnest_secrets.bucket
}

output "shopnest_kms_key_arn" {
  value = aws_kms_key.shopnest.arn
}
