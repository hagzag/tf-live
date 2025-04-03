# accounts.hcl — used only by the bootstrap module.
# The live repo uses per-directory account.hcl files instead.
#
# WIRE: Replace account_id values with your real AWS account IDs.
#       Replace profile values with your AWS SSO profile names from ~/.aws/config.
locals {
  accounts = {
    mgmt = { alias = "mgmt", profile = "your-mgmt-profile", region = "eu-west-1", account_id = "111111111111" }
    dev  = { alias = "dev",  profile = "your-dev-profile",  region = "eu-west-1", account_id = "222222222222" }
    prod = { alias = "prod", profile = "your-prod-profile", region = "us-east-1", account_id = "333333333333" }
  }
}
