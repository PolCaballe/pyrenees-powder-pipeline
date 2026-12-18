module "storage" {
  source = "../../modules/storage"

  name_prefix     = "pyrenees-powder-local"
  raw_bucket_name = "pyrenees-powder-raw-local"
  force_destroy   = true
  enable_pitr     = false
}

module "messaging" {
  source = "../../modules/messaging"

  name_prefix = "pyrenees-powder-local"
}
