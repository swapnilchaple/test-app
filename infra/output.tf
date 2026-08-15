# Values printed after `terraform apply`, and readable by other tools
# (e.g. CI/CD scripts) via `terraform output`.

output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

# Map of service name -> ECR repo URL, e.g. { gateway = "...", orders = "..." }
# used by CI to know where to push each service's Docker image.
output "ecr_repository_urls" {
  value = { for k, r in aws_ecr_repository.services : k => r.repository_url }
}

output "ecs_cluster_name" {
  value = aws_ecs_cluster.main.name
}

output "namespace_arn" {
  value = aws_service_discovery_http_namespace.main.arn
}

output "alb_url" {
  value = "http://${aws_lb.main.dns_name}"
}

output "github_actions_role_arn" {
  value = aws_iam_role.github_actions.arn
}
