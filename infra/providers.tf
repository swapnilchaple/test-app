# Configures how Terraform talks to AWS for creating/updating/destroying
# the actual resources (separate from the "backend" above, which is only
# about where the state file lives).
provider "aws" {
  region  = "ap-south-1"
  profile = "terraform-demo" # local AWS CLI profile to authenticate as

  # Tags applied automatically to every resource this provider creates,
  # so anything in the account can be traced back to this project.
  default_tags {
    tags = {
        Project = var.project
        ManagedBy = "terraform"
    }
  }
}