# The two application services: "orders" is internal-only (called by
# gateway via Service Connect), "gateway" is the public-facing one, wired
# to the ALB. Each gets an ECS task definition (what to run) and an ECS
# service (how many copies, keeping them running).

locals {
  gateway_image = "${aws_ecr_repository.services["gateway"].repository_url}:latest"
  orders_image  = "${aws_ecr_repository.services["orders"].repository_url}:latest"
}

# ---------- orders (internal) ----------
resource "aws_ecs_task_definition" "orders" {
  family                   = "${var.project}-orders"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc" # required by Fargate; gives each task its own ENI/IP
  cpu                      = 256
  memory                   = 512
  execution_role_arn       = aws_iam_role.task_execution.arn
  task_role_arn            = aws_iam_role.task.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([{
    name      = "orders"
    image     = local.orders_image
    essential = true
    portMappings = [
      { name = "orders", containerPort = 3000, protocol = "tcp" } # 'name' is what Service Connect keys on
    ]
    environment = [{ name = "PORT", value = "3000" }]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = aws_cloudwatch_log_group.services["orders"].name
        "awslogs-region"        = var.region
        "awslogs-stream-prefix" = "orders"
      }
    }
  }])
}

# Keeps the desired number of "orders" tasks running; not attached to the
# ALB since nothing outside the cluster calls it directly.
resource "aws_ecs_service" "orders" {
  name            = "orders"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.orders.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = aws_subnet.public[*].id
    security_groups  = [aws_security_group.service.id]
    assign_public_ip = true # needed to pull from ECR without a NAT gateway
  }

  # Register 'orders' in the namespace as a server, reachable at http://orders:3000
  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.main.arn
    service {
      port_name      = "orders"
      discovery_name = "orders"
      client_alias {
        port     = 3000
        dns_name = "orders"
      }
    }
  }

  # The pipeline updates task_definition & desired_count; don't let Terraform revert it
  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }
}

# ---------- gateway (public) ----------
resource "aws_ecs_task_definition" "gateway" {
  family                   = "${var.project}-gateway"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512
  execution_role_arn       = aws_iam_role.task_execution.arn
  task_role_arn            = aws_iam_role.task.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([{
    name      = "gateway"
    image     = local.gateway_image
    essential = true
    portMappings = [
      { name = "gateway", containerPort = 8080, protocol = "tcp" }
    ]
    environment = [
      { name = "PORT", value = "8080" },
      { name = "ORDERS_URL", value = "http://orders:3000" } # resolves via the namespace
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = aws_cloudwatch_log_group.services["gateway"].name
        "awslogs-region"        = var.region
        "awslogs-stream-prefix" = "gateway"
      }
    }
  }])
}

# Keeps the desired number of "gateway" tasks running, and registers them
# with the ALB target group so public traffic reaches them.
resource "aws_ecs_service" "gateway" {
  name            = "gateway"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.gateway.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = aws_subnet.public[*].id
    security_groups  = [aws_security_group.service.id]
    assign_public_ip = true
  }

  # Unlike "orders", gateway is reachable from the internet via the ALB.
  load_balancer {
    target_group_arn = aws_lb_target_group.gateway.arn
    container_name   = "gateway"
    container_port   = 8080
  }

  # gateway is a Service Connect client (it calls 'orders'); namespace inherited
  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.main.arn
  }

  depends_on = [aws_lb_listener.http]

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }
}
