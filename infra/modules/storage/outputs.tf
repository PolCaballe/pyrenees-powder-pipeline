output "raw_bucket_name" {
  description = "Name of the S3 bucket storing raw Open-Meteo payloads."
  value       = aws_s3_bucket.raw.bucket
}

output "raw_bucket_arn" {
  description = "ARN of the S3 bucket storing raw Open-Meteo payloads."
  value       = aws_s3_bucket.raw.arn
}

output "forecasts_table_name" {
  description = "Name of the DynamoDB table storing scored resort forecasts."
  value       = aws_dynamodb_table.forecasts.name
}

output "forecasts_table_arn" {
  description = "ARN of the DynamoDB table storing scored resort forecasts."
  value       = aws_dynamodb_table.forecasts.arn
}
