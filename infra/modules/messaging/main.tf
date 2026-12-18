resource "aws_sqs_queue" "ingestion_dlq" {
  name                      = "${var.name_prefix}-ingestion-dlq"
  message_retention_seconds = 1209600
  sqs_managed_sse_enabled   = true
  tags                      = var.tags
}

resource "aws_sqs_queue" "ingestion" {
  name                       = "${var.name_prefix}-ingestion-queue"
  visibility_timeout_seconds = var.visibility_timeout_seconds
  receive_wait_time_seconds  = 10
  sqs_managed_sse_enabled    = true

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.ingestion_dlq.arn
    maxReceiveCount     = var.max_receive_count
  })

  tags = var.tags
}

resource "aws_sns_topic" "powder_alerts" {
  name              = "${var.name_prefix}-powder-alerts"
  kms_master_key_id = var.sns_kms_key_id
  tags              = var.tags
}
