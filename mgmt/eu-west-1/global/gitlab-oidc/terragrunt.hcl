# Include all settings from the root root.hcl file
include {
  path = find_in_parent_folders("root.hcl")
}

locals {
  proj = read_terragrunt_config(find_in_parent_folders("proj.hcl"))
}

# This module is skipped by default in CI — apply it once manually after bootstrap.
skip = get_env("TG_SKIP_MODULE", "true")

terraform {
  source = "git::https://github.com/terraform-module/terraform-aws-gitlab-oidc-provider.git?ref=v1.0.0&depth=1"
}

inputs = {
  enabled                   = true
  attach_admin_policy       = true
  attach_read_only_policy   = false
  create_oidc_provider      = true
  # WIRE: update this role name to match your naming convention
  role_name                 = "gitlab-ci-oidc-role"
  repositories              = [for repo in local.proj.locals.gitlab_repos : "project_path:${repo}"]
  oidc_role_attach_policies = ["arn:aws:iam::aws:policy/AdministratorAccess"]
}
