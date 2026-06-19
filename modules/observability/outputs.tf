output "log_group_name" {
  description = "CloudWatch log group name"
  value       = aws_cloudwatch_log_group.finapi.name
}

output "sns_topic_arn" {
  description = "SNS topic ARN"
  value       = aws_sns_topic.alerts.arn
}

output "billing_sns_topic_arn" {
  description = "SNS topic ARN for billing alarms (us-east-1)"
  value       = aws_sns_topic.billing_alerts.arn
}
