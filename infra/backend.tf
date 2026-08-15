terraform {
  backend "s3" {
    bucket       = "demo-terraform-bucket-9826"
    key          = "ecs-lab/prod/terraform.tfstate"
    region       = "ap-south-1"
    profile      = "terraform-demo" # backend blocks can't use var.profile_name — must match it literally
    encrypt      = true
    use_lockfile = true # (or dynamodb_table for locking)
  }
}
