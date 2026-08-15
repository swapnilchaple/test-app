provider "aws" {
  region  = "ap-south-1"
  profile = "terraform-demo"

  default_tags {
    tags = {
        Project = var.project
        ManagedBy = "terraform"
    }
  }
}