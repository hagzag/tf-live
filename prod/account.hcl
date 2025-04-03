locals {
  # WIRE: Replace with your prod AWS account ID
  account_id    = "333333333333"
  account_alias = basename(get_terragrunt_dir())
  type          = "env"
}
