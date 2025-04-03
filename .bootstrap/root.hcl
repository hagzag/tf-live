# Bootstrap root.hcl — different from the main root.hcl.
# Uses SSO profiles directly (no role assumption) because TerraformAutomationRole
# doesn't exist yet when bootstrap runs.
locals {
  account_config = read_terragrunt_config(find_in_parent_folders("accounts.hcl"))
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
%{for alias, config in local.account_config.locals.accounts~}
provider "aws" {
  alias   = "${format("%s", alias)}"
  profile = "${format("%s", config.profile)}"
  region  = "${format("%s", config.region)}"
}

%{endfor~}
EOF
}

remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    # WIRE: Replace with your actual S3 state bucket name (must exist before bootstrap)
    bucket       = "your-terraform-state-bucket"
    key          = "${path_relative_to_include()}/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}
