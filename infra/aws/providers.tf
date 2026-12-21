terraform {
  required_version = ">= 1.12.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project  = "ShopNest"
      Owner    = "Keerthana"
      Capstone = "CAP01"
      Env      = "dev"
      Expiry   = var.expiry
    }
  }
}
