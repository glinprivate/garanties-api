terraform {
  required_version = ">= 1.11"
  backend "s3" {
    bucket       = "garanties-tfstate-512130744003"
    key          = "live/terraform.tfstate"
    region       = "eu-west-3"
    encrypt      = true
    use_lockfile = true # verrou natif S3, sans DynamoDB
  }
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
}