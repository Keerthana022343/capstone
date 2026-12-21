data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "shopnest_secrets" {
  bucket = "cap01-shopnest-secrets-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name = "shopnest-secrets"
  }
}

resource "aws_s3_bucket_public_access_block" "shopnest" {
  bucket = aws_s3_bucket.shopnest_secrets.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "shopnest" {
  bucket = aws_s3_bucket.shopnest_secrets.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "shopnest" {
  bucket = aws_s3_bucket.shopnest_secrets.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.shopnest.arn
    }

    bucket_key_enabled = true
  }
}
