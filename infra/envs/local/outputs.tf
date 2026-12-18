output "raw_bucket_name" {
  description = "Local S3 raw forecast bucket name."
  value       = module.storage.raw_bucket_name
}

output "raw_bucket_arn" {
  description = "Local S3 raw forecast bucket ARN."
  value       = module.storage.raw_bucket_arn
}

output "forecasts_table_name" {
  description = "Local DynamoDB forecasts table name."
  value       = module.storage.forecasts_table_name
}

output "forecasts_table_arn" {
  description = "Local DynamoDB forecasts table ARN."
  value       = module.storage.forecasts_table_arn
}

output "ingestion_queue_url" {
  description = "Local SQS ingestion queue URL."
  value       = module.messaging.ingestion_queue_url
}

output "ingestion_queue_arn" {
  description = "Local SQS ingestion queue ARN."
  value       = module.messaging.ingestion_queue_arn
}

output "dlq_url" {
  description = "Local SQS Dead-Letter Queue URL."
  value       = module.messaging.dlq_url
}

output "dlq_arn" {
  description = "Local SQS Dead-Letter Queue ARN."
  value       = module.messaging.dlq_arn
}

output "alerts_topic_arn" {
  description = "Local SNS powder alerts topic ARN."
  value       = module.messaging.alerts_topic_arn
}
