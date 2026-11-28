variable "deployer_role_arn" {
  type = string
}

provider "aws" {
  region                      = "us-east-1"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true

  assume_role {
    role_arn = var.deployer_role_arn
  }
}

resource "aws_s3_bucket" "orders" {
  bucket = "orders-assets-111122223333"
}
