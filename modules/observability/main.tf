resource "aws_cloudwatch_log_group" "finapi" {
  name_prefix        = "/finapi/dev"
  retention_in_days  = var.log_retention_days
}

resource "aws_sns_topic" "alerts" {
  name = "finapi-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  protocol  = "email"
  endpoint  = var.notification_email
  topic_arn = aws_sns_topic.alerts.arn
}

resource "aws_cloudwatch_metric_alarm" "http_5xx" {
  alarm_name          = "finapi-http-5xx"
  namespace           = "AWS/ApplicationELB"
  metric_name         = "HTTPCode_Target_5XX_Count"
  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 2
  threshold           = 5
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "latency" {
  alarm_name          = "finapi-latency"
  namespace           = "AWS/ApplicationELB"
  metric_name         = "TargetResponseTime"
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 2
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]
}

resource "aws_sns_topic" "billing_alerts" {
  provider = aws.us_east_1
  name     = "finapi-billing-alerts"
}

resource "aws_sns_topic_subscription" "billing_email" {
  provider = aws.us_east_1
  protocol  = "email"
  endpoint  = var.notification_email
  topic_arn = aws_sns_topic.billing_alerts.arn
}

resource "aws_cloudwatch_metric_alarm" "estimated_charges" {
  provider = aws.us_east_1

  alarm_name          = "finapi-estimated-charges"
  namespace           = "AWS/Billing"
  metric_name         = "EstimatedCharges"
  statistic           = "Maximum"
  period              = 86400
  evaluation_periods  = 1
  threshold           = var.estimated_charges_threshold
  comparison_operator = "GreaterThanOrEqualToThreshold"

  dimensions = {
    Currency = "USD"
  }

  alarm_actions = [aws_sns_topic.billing_alerts.arn]
}

resource "aws_budgets_budget" "monthly" {
  name         = "finapi-monthly-budget"
  budget_type  = "COST"
  limit_amount = var.monthly_budget_usd
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    threshold                  = 80
    threshold_type         = "PERCENTAGE"
    notification_type      = "ACTUAL"
    comparison_operator    = "GREATER_THAN"
    subscriber_email_addresses = [var.notification_email]
  }
}
