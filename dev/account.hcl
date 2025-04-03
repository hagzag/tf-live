locals {
  # WIRE: Replace with your dev AWS account ID
  account_id    = "222222222222"
  account_alias = basename(get_terragrunt_dir())
  type          = "env"
}
