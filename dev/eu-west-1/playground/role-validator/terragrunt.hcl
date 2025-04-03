include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  account = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  proj    = read_terragrunt_config(find_in_parent_folders("proj.hcl"))
  region  = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  env     = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  aws_region  = local.region.locals.aws_region
  environment = local.env.locals.env_name
  project     = local.proj.locals.github_org
  account_id  = local.account.locals.account_id

  tags = {
    Terraform   = "true"
    Resource    = "role-validator"
    Environment = local.environment
    Project     = local.project
  }

  # Prefer env-level pin; fall back to proj-level default
  module_tag = try(local.env.locals.modules_tag, local.proj.locals.modules_tag)
}

terraform {
  source = "git::${local.proj.locals.modules_repo}//role-validator?ref=${local.module_tag}"
}

inputs = {}
