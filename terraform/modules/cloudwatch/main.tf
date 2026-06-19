###############################################################################
# Module: CloudWatch
# Creates a log group for ECS container logs and a basic dashboard.
###############################################################################

resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/${var.project}-${var.environment}"
  retention_in_days = var.log_retention_days

  tags = { Name = "${var.project}-${var.environment}-logs" }
}

# ── Basic Dashboard ───────────────────────────────────────────────────────────
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project}-${var.environment}"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "log"
        x      = 0
        y      = 0
        width  = 24
        height = 6
        properties = {
          title   = "ECS Application Logs"
          view    = "table"
          region  = "ap-southeast-1"
          query   = "SOURCE '${aws_cloudwatch_log_group.ecs.name}' | fields @timestamp, @message | sort @timestamp desc | limit 100"
          logGroupNames = [aws_cloudwatch_log_group.ecs.name]
        }
      }
    ]
  })
}

# ── Alarm: ECS task stopped ───────────────────────────────────────────────────
resource "aws_cloudwatch_metric_alarm" "ecs_task_stopped" {
  alarm_name          = "${var.project}-${var.environment}-ecs-task-stopped"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "RunningTaskCount"
  namespace           = "ECS/ContainerInsights"
  period              = 60
  statistic           = "Average"
  threshold           = 1
  alarm_description   = "Alert when ECS task count drops below 1"

  dimensions = {
    ClusterName = "${var.project}-${var.environment}-cluster"
    ServiceName = "${var.project}-${var.environment}-service"
  }

  treat_missing_data = "breaching"
}
