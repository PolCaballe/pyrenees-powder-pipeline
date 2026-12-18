provider "aws" {
  region = var.aws_region

  # Local AWS Emulator compatibility flags; credentials, endpoint URL,
  # and CA bundle are supplied via scripts/emulator-env.sh (SigV4 enforced).
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  default_tags {
    tags = {
      Project     = "pyrenees-powder-pipeline"
      Environment = "local"
      ManagedBy   = "opentofu"
    }
  }
}
