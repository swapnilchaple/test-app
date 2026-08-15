# Pins the Terraform CLI and AWS provider versions so everyone (and CI)
# runs this project against the same tested versions.
terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
