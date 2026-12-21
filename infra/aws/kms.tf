resource "aws_kms_key" "shopnest" {
  description             = "KMS key for ShopNest signing secret"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  tags = {
    Name = "shopnest-kms-key"
  }
}

resource "aws_kms_alias" "shopnest" {
  name          = "alias/shopnest-signing-key"
  target_key_id = aws_kms_key.shopnest.key_id
}
