output "log_group_name" {
  description = "CloudWatch log group name"
  value       = module.observability.log_group_name
}

output "sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications"
  value       = module.observability.sns_topic_arn
}

output "billing_sns_topic_arn" {
  description = "SNS topic ARN for billing alarms (us-east-1)"
  value       = module.observability.billing_sns_topic_arn
}
