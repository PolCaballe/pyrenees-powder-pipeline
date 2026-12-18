variable "name_prefix" {
  description = "Resource name prefix for storage resources."
  type        = string
}

variable "raw_bucket_name" {
  description = "Globally unique S3 bucket name for raw forecast JSON payloads."
  type        = string
}

variable "raw_retention_days" {
  description = "Number of days to retain raw forecast objects in S3 before expiration."
  type        = number
  default     = 90
}

variable "force_destroy" {
  description = "Allow destroying a non-empty S3 bucket (intended for ephemeral local/test setups)."
  type        = bool
  default     = false
}

variable "enable_pitr" {
  description = "Enable DynamoDB point-in-time recovery."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to all storage resources."
  type        = map(string)
  default     = {}
}
