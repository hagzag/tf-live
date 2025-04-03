locals {
  env_name = basename(get_terragrunt_dir())

  environment_tags = {
    "environment" = local.env_name
  }
}
