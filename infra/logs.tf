# One CloudWatch log group per service, so `docker logs`-style container
# output ends up somewhere queryable instead of vanishing when a task stops.
resource "aws_cloudwatch_log_group" "services" {
  for_each          = toset(["gateway", "orders"])
  name              = "/ecs/${var.project}/${each.key}"
  retention_in_days = 7 # auto-delete old logs after a week to control cost
}
