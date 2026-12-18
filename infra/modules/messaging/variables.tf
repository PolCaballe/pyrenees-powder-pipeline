variable "name_prefix" {
  description = "Resource name prefix for messaging resources."
  type        = string
}

variable "visibility_timeout_seconds" {
  description = "SQS visibility timeout in seconds for forecast processing messages."
  type        = number
  default     = 60
}

variable "max_receive_count" {
  description = "Maximum SQS delivery attempts before moving messages to the Dead-Letter Queue."
  type        = number
  default     = 3
}

variable "sns_kms_key_id" {
  description = "Optional KMS key ID/alias for SNS topic server-side encryption."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to all messaging resources."
  type        = map(string)
  default     = {}
}
