# ECS Service Connect namespace: lets services in the cluster discover and
# call each other by name (e.g. gateway -> http://orders:3000) instead of
# hardcoding IPs.
resource "aws_service_discovery_http_namespace" "main" {
  name        = var.project
  description = "Service connect namespace for ${var.project}"
}

# The ECS cluster that runs the app's containers (gateway, orders, etc).
resource "aws_ecs_cluster" "main" {
  name = "${var.project}-cluster"


  setting {
    name  = "containerInsights" # enables CloudWatch Container Insights (CPU/memory/metrics dashboards)
    value = "enabled"
  }

  # Makes the namespace above the default one new services connect through,
  # so each ECS service doesn't have to declare it individually.
  service_connect_defaults {
    namespace = aws_service_discovery_http_namespace.main.arn
  }
}

# Runs the cluster on Fargate, so there are no EC2 instances to manage —
# AWS provisions the compute per task behind the scenes.
resource "aws_ecs_cluster_capacity_providers" "name" {
  cluster_name       = aws_ecs_cluster.main.name
  capacity_providers = ["FARGATE"]

  default_capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
  }
}
