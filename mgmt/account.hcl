locals {
  # WIRE: Replace with your management AWS account ID
  account_id    = "111111111111"
  account_alias = basename(get_terragrunt_dir())
  type          = "mgmt"
}
