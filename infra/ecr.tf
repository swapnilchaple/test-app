# Container image registries: one ECR repo per service (gateway, orders)
# that this app's Docker images get pushed to and ECS pulls from.
resource "aws_ecr_repository" "services" {
  for_each = toset(["gateway", "orders"])

  name                 = "${var.project}/${each.key}"
  image_tag_mutability = "MUTABLE"
  force_delete         = true # allows `terraform destroy` to remove the repo even if it still has images

  image_scanning_configuration {
    scan_on_push = true # automatically scan images for known vulnerabilities on push
  }

  tags = { Name = "${var.project}-${each.key}" }
}

# Keeps each repo from growing unbounded by auto-deleting older images,
# keeping only the most recent 10 per service.
resource "aws_ecr_lifecycle_policy" "services" {
  for_each   = aws_ecr_repository.services
  repository = each.value.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Expire all but the last 10 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 10
      }
      action = { type = "expire" }
    }]
  })
}
