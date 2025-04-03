# Include all settings from the root root.hcl file
include {
  path = find_in_parent_folders("root.hcl")
}

locals {
  proj = read_terragrunt_config(find_in_parent_folders("proj.hcl"))
}

# This module is skipped by default in CI — apply it once manually after bootstrap
# to register the OIDC provider, then set TG_SKIP_MODULE=false to manage it via CI.
skip = get_env("TG_SKIP_MODULE", "true")

terraform {
  # Uses the upstream GitHub OIDC module — no wrapper needed here
  source = "git::https://github.com/unfunco/terraform-aws-oidc-github?ref=v1.8.0&depth=1"
}

inputs = {
  enabled                 = true
  attach_admin_policy     = true
  attach_read_only_policy = false
  create_oidc_provider    = false  # provider already exists; set true on first run
  # WIRE: update this role name to match your naming convention
  iam_role_name           = "github-actions-oidc-role"
  github_repositories     = local.proj.locals.github_repositories
}
