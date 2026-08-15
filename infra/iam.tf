# IAM roles ECS needs to run tasks. There are two, for different purposes:
# - task_execution: used BY ECS/Fargate itself to pull images and ship logs.
# - task: used BY the application code inside the container to call AWS APIs.
# Both trust only the ECS tasks service to assume them.

# Trust policy shared by both roles below: only the ECS tasks service
# is allowed to assume these roles.
data "aws_iam_policy_document" "ecs_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

# Role ECS/Fargate assumes on our behalf to pull images from ECR and
# write container logs to CloudWatch — not used by app code directly.
resource "aws_iam_role" "task_execution" {
  name               = "${var.project}-task-execution"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume.json
}

# Grants the task execution role the standard AWS-managed permissions
# it needs (ECR pull, CloudWatch Logs write).
resource "aws_iam_role_policy_attachment" "task_execution" {
  role       = aws_iam_role.task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Role assumed by the application code running inside each container.
# Currently has no extra permissions attached — add policies here as the
# app needs to call other AWS services (S3, DynamoDB, etc).
resource "aws_iam_role" "task" {
  name               = "${var.project}-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume.json
}
