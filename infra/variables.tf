# Input variables shared across all the .tf files in this project.
# Change the defaults here rather than hunting through every resource.

# Short name used as a prefix for resource names/tags (e.g. "test-app-vpc").
variable "project" {
  type    = string
  default = "test-app"
}

# AWS region all resources are created in.
variable "region" {
  type    = string
  default = "ap-south-1"
}

# IP address range for the VPC; subnets below are carved out of this block.
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "github_repo" {
  type        = string
  description = "GitHub repo in owner/name form, e.g. your-username/test-app"
}
