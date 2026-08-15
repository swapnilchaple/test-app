# Firewall rules (security groups) controlling what traffic can reach
# the load balancer and the ECS tasks behind it.

# Attached to the ALB: open to the public internet on port 80 only.
resource "aws_security_group" "alb" {
  name        = "${var.project}-alb-sg"
  description = "Public HTTP into the ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${var.project}-alb-sg" }
}

# Attached to the ECS tasks (gateway + orders): not reachable from the
# internet directly, only from the ALB and from other tasks in the same
# group.
resource "aws_security_group" "service" {
  name        = "${var.project}-service-sg"
  description = "ECS tasks"
  vpc_id      = aws_vpc.main.id

  # Lets the ALB forward requests to the gateway container's port.
  ingress {
    description     = "Gateway port from the ALB"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # Service-to-service traffic (Service Connect) between tasks in this SG
  ingress {
    description = "Intra-service traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${var.project}-service-sg" }
}
