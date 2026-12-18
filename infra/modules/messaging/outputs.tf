output "ingestion_queue_url" {
  description = "URL of the SQS ingestion queue."
  value       = aws_sqs_queue.ingestion.url
}

output "ingestion_queue_arn" {
  description = "ARN of the SQS ingestion queue."
  value       = aws_sqs_queue.ingestion.arn
}

output "dlq_url" {
  description = "URL of the SQS Dead-Letter Queue."
  value       = aws_sqs_queue.ingestion_dlq.url
}

output "dlq_arn" {
  description = "ARN of the SQS Dead-Letter Queue."
  value       = aws_sqs_queue.ingestion_dlq.arn
}

output "alerts_topic_arn" {
  description = "ARN of the SNS powder alerts topic."
  value       = aws_sns_topic.powder_alerts.arn
}
