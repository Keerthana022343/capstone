terraform {
  backend "s3" {
    bucket       = "cap01-keerthana-tfstate-457553344094"
    key          = "shopnest/aws/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
