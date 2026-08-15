# Tells Terraform where to store its state file (the record of what
# infrastructure it has created). State lives in S3 instead of on a
# developer's laptop so the whole team shares one source of truth.
terraform {
  backend "s3" {
    bucket       = "demo-terraform-bucket-9826"     # S3 bucket that holds the state file
    key          = "ecs-lab/prod/terraform.tfstate" # path of the state file inside the bucket
    region       = "ap-south-1"
    profile      = "terraform-demo" # AWS CLI profile to authenticate with; backend blocks can't use var.profile_name — must match it literally
    encrypt      = true             # encrypt the state file at rest (it can contain sensitive resource data)
    use_lockfile = true             # prevents two people from running terraform apply at the same time (or dynamodb_table for locking)
  }
}
