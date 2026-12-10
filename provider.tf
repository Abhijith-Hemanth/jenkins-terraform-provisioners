
terraform {
  backend "s3" {
    bucket       = "jenkins-terraform-state-2026-abhijith"
    key          = "jenkins-terraform/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.aws_region
}